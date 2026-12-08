--[[
	SIGNATURES (firme): un tocco unico per le 50 parole piu' scritte, fatto solo combinando
	i comportamenti che esistono gia' (proiettili, esplosioni, spinte, stati, scatti).
	Lista giudicata dal critico (vedi docs/DESIGN_PVP.md, "Firme v1").

	Campi di una firma (tutti facoltativi):
	  route      "creature" | "weapon" | "power" | "object" | "big" | "custom"  (cambia la strada)
	  spec       campi in piu' per lo spawn dell'NPC (atk, speed, hp, still, castRange...)
	  onUnit(u, rec, G)          dopo lo spawn di ogni unita' (qui si mette u.special)
	  onSpawn(rec, G)            dopo lo spawn di tutta l'idea
	  custom(rec, spot, dir, G)  route "custom": fa tutto da sola
	  onLand(rec, unit, G)       cose che cadono dal cielo: all'atterraggio
	  onEnd(rec, G)              quando l'idea sparisce
	  replaceUse(ps, item, w, G) arma: al posto dell'uso normale (ritorna true)
	  onUse(ps, item, w, G)      arma/potere: dopo l'uso (w.n = numero del colpo)
	u.special = { every, range, fn(u, target, dist, G) -> true se ha fatto la mossa, pause }

	Regole: ogni attacco ha un avviso visibile >= 0,5 s; una firma fa al massimo ~60 danni
	in tutto per idea (CAP); nessun controllo a catena (lo limita G.status).
]]

local Signatures = {}
local G
local SIG = {}
Signatures.SIG = SIG

local CAP = 60
Signatures.stats = {} -- danni fatti dalle firme, per voce (per i test)
Signatures.uses = {} -- usi delle armi con firma (per i test)
Signatures.fired = {} -- firme senza danni che sono scattate (per i test)
local function mark(id)
	Signatures.fired[id] = (Signatures.fired[id] or 0) + 1
end

local function now()
	return G.now()
end

-- danno della firma con il tetto per idea (rec o arma)
local function deal(src, t, dmg, info, bag)
	if not t or not t.alive then
		return 0
	end
	bag = bag or src
	bag.sigDone = bag.sigDone or 0
	local left = CAP - bag.sigDone
	if left <= 0 then
		return 0
	end
	dmg = math.min(dmg, left)
	local done = G.damage(src, t, dmg, info or {}) or 0
	bag.sigDone = bag.sigDone + (done > 0 and done or dmg)
	local it = (bag.item and bag.item.id) or (src.item and src.item.id) or "?"
	Signatures.stats[it] = (Signatures.stats[it] or 0) + done
	return done
end

local function warn(pos, r, time, c)
	G.fx("warn", { pos = pos, r = r, time = time, c = c or Color3.fromRGB(255, 70, 50) })
end

local function aimPos(ps)
	local u = ps.unit
	if ps.aim and typeof(ps.aim.pos) == "Vector3" then
		return ps.aim.pos
	end
	return u.root.Position + u.root.CFrame.LookVector * 30
end

local function flat(v)
	local f = Vector3.new(v.X, 0, v.Z)
	if f.Magnitude < 0.01 then
		return Vector3.new(0, 0, -1)
	end
	return f.Unit
end

local function ownerUnitOf(u)
	local p = u.owner
	local ps = p and G.players[p]
	return ps and ps.unit
end

local function proj(owner, from, vel, opts)
	local visual, orient = G.projVisual(opts.look or "ball", opts.c, opts.size or 1)
	local spec = {
		owner = owner,
		pos = from,
		vel = vel,
		gravity = opts.gravity or 0,
		radius = opts.radius or 1,
		life = opts.life or 3,
		visual = visual,
		orient = orient,
		dmg = 0,
		fx = opts.fx or {},
		bounce = opts.bounce,
		back = opts.back,
		pierce = opts.pierce,
		spin = opts.spin,
		-- i lanci ad arco con onLand passano attraverso le unita' (esplodono a terra)
		onHit = opts.onHit or (opts.onLand and function()
			return true
		end) or nil,
		onLand = opts.onLand,
		onEnd = opts.onEnd,
	}
	return G.launch(spec)
end

-- chi c'e' nel cono davanti
local function inCone(u, from, dir, range, dot)
	local out = {}
	local list = G.targets(u.team, from, range)
	for i = 1, #list do
		local o = list[i].u
		local d = flat(G.pos(o) - from)
		if d:Dot(dir) >= (dot or 0.5) then
			out[#out + 1] = o
		end
	end
	return out
end

local function uPos(u)
	return u.pos or G.pos(u)
end

---------------------------------------------------------------------
-- 1 drago: si abbassa, avviso a cono, soffia fuoco (bruciatura, non si somma)
---------------------------------------------------------------------
SIG.drago = {
	onUnit = function(u, rec)
		u.hover = 4
		u.special = {
			every = 3.5,
			range = 22,
			fn = function(me, t)
				local from = uPos(me) + Vector3.new(0, 2, 0)
				local dir = flat(G.pos(t) - from)
				me.hover = 1
				warn(from + dir * 9, 7, 0.5, Color3.fromRGB(255, 120, 30))
				G.after(0.5, function()
					if not me.alive then
						return
					end
					G.fx("cone", { from = from, dir = dir, range = 18, c = Color3.fromRGB(255, 110, 30) })
					for _, o in ipairs(inCone(me, from, dir, 18, 0.55)) do
						deal(me, o, 8, { fx = { fire = true }, pos = G.pos(o) }, rec)
						G.status(o, "burn", 3, 1, me)
					end
					G.after(0.6, function()
						me.hover = 4
					end)
				end, "firma drago")
				return true
			end,
		}
	end,
}

---------------------------------------------------------------------
-- 2 distributore: lattine che rimbalzano; alla fine un ventaglio di 6
---------------------------------------------------------------------
local function can(u, from, to, rec)
	local vel = G.arcVel(from, to, 0.8, 110)
	proj(u, from, vel, {
		look = "ball",
		c = Color3.fromRGB(220, 40, 40),
		size = 0.6,
		gravity = 110,
		bounce = 2,
		radius = 1.2,
		spin = 3,
		onHit = function(p, o)
			deal(u, o, 6, { knock = 15, pos = G.pos(o) }, rec)
			return false
		end,
	})
	G.fx("cast", { model = u.model, c = Color3.fromRGB(220, 40, 40), kind = "shoot" })
end

SIG.distributore_automatico = {
	route = "object",
	spec = { atk = "cast", still = true, castRange = 0, speed = 0 },
	onUnit = function(u, rec)
		u.special = {
			every = 1.6,
			range = 45,
			fn = function(me, t)
				can(me, uPos(me) + Vector3.new(0, me.height * 0.5, 0), G.pos(t), rec)
				return true
			end,
		}
	end,
	onEnd = function(rec)
		local u = rec.units[1]
		if not u or not u.alive then
			return
		end
		local from = uPos(u) + Vector3.new(0, u.height * 0.5, 0)
		local look = u.facing or Vector3.new(0, 0, -1)
		for i = 1, 6 do
			local a = math.rad(-50 + (i - 1) * 20)
			local d = CFrame.Angles(0, a, 0):VectorToWorldSpace(look)
			can(u, from, from + d * 22 - Vector3.new(0, from.Y - uPos(u).Y, 0), rec)
		end
	end,
}

---------------------------------------------------------------------
-- 3 rana: lingua (12 studs) che tira il nemico davanti a te
---------------------------------------------------------------------
SIG.rana = {
	onUse = function(ps, item)
		local u = ps.unit
		local from = u.root.Position
		local dir = flat(aimPos(ps) - from)
		local best = inCone(u, from, dir, 12, 0.6)[1]
		local to = best and G.pos(best) or (from + dir * 12)
		G.fx("line", { from = from + Vector3.new(0, 1, 0), to = to, c = Color3.fromRGB(255, 120, 150), w = 0.4 })
		if best then
			G.knock(best, (from - G.pos(best)).Unit * 55 + Vector3.new(0, 12, 0))
			deal(u, best, 6, { pos = to }, ps)
		end
	end,
}

---------------------------------------------------------------------
-- 4 squalo: pinna e cerchio d'acqua sotto il bersaglio, poi morso che lancia in alto
---------------------------------------------------------------------
SIG.squalo = {
	onUnit = function(u, rec)
		u.special = {
			every = 4,
			range = 30,
			fn = function(me, t)
				local at = G.ground(G.pos(t))
				warn(at, 5, 0.8, Color3.fromRGB(60, 150, 255))
				G.after(0.8, function()
					if not me.alive then
						return
					end
					G.fx("geyser", { pos = at, r = 5, c = Color3.fromRGB(80, 170, 255) })
					for _, e in ipairs(G.targets(me.team, at, 5)) do
						deal(me, e.u, 15, { fx = { water = true }, pos = at }, rec)
						G.knock(e.u, Vector3.new(0, 70, 0))
					end
				end, "firma squalo")
				return true
			end,
		}
	end,
}

---------------------------------------------------------------------
-- 5 spada: ogni 3 fendenti un'onda tagliente che trapassa
---------------------------------------------------------------------
SIG.spada = {
	onUse = function(ps, item, w)
		if not w or w.n % 3 ~= 0 then
			return
		end
		local u = ps.unit
		local from = u.root.Position + Vector3.new(0, 1, 0)
		local dir = flat(aimPos(ps) - from)
		local hit = {}
		proj(u, from, dir * 70, {
			look = "laser",
			c = item.colors[1],
			size = 2,
			radius = 2.5,
			life = 0.6,
			pierce = true,
			onHit = function(p, o)
				if not hit[o] then
					hit[o] = true
					deal(u, o, item.d * 0.8, { dir = dir, knock = 25, pos = G.pos(o) }, w)
				end
				return true
			end,
		})
		G.fx("swing", { model = u.model, c = item.colors[1] })
	end,
}

---------------------------------------------------------------------
-- 6 bomba: si lancia, avviso a terra 2 s, grande spinta
---------------------------------------------------------------------
SIG.bomba = {
	route = "weapon",
	replaceUse = function(ps, item, w)
		local u = ps.unit
		local from = u.root.Position + Vector3.new(0, 2, 0)
		local to = aimPos(ps)
		if (to - from).Magnitude > 45 then
			to = from + (to - from).Unit * 45
		end
		proj(u, from, G.arcVel(from, to, 0.7, 110), {
			look = "ball",
			c = Color3.fromRGB(30, 30, 30),
			size = 1.2,
			gravity = 110,
			life = 4,
			onLand = function(p, pos)
				warn(pos, 12, 2, Color3.fromRGB(255, 60, 40))
				G.after(2, function()
					G.explode(u, pos + Vector3.new(0, 1, 0), 12, 30, { knock = 95, fx = {} })
				end, "firma bomba")
			end,
		})
		return true
	end,
}

---------------------------------------------------------------------
-- 7 casa: cade (+20), poi resta 8 s come riparo
---------------------------------------------------------------------
SIG.casa = {
	onLand = function(rec, me)
		for _, e in ipairs(G.targets(me.team, me.pos, 8)) do
			deal(me, e.u, 20, { knock = 30, pos = G.pos(e.u) }, rec)
		end
		me.lifeEnd = now() + 8
		me.atk = "cast"
		me.castRange = 0
		me.speed = 0
	end,
}

---------------------------------------------------------------------
-- 8 banana: 3 bucce intorno a te; chi le pesta scivola (una volta sola, mai il proprietario)
---------------------------------------------------------------------
SIG.banana = {
	route = "custom",
	custom = function(rec, spot, dir)
		local ps = rec.ps
		local u = ps.unit
		local base = u.root.Position
		local peels = {}
		for i = 1, 3 do
			local a = (i / 3) * math.pi * 2 + math.random()
			local pos = G.ground(base + Vector3.new(math.cos(a) * 6, 0, math.sin(a) * 6))
			local part = G.zonePart(1.6, Color3.fromRGB(255, 225, 60), "disc", 0)
			part.Material = Enum.Material.SmoothPlastic
			part.CFrame = CFrame.new(pos + Vector3.new(0, 0.25, 0)) * CFrame.Angles(0, 0, math.rad(90))
			part.Parent = G.Folders.Effects
			peels[#peels + 1] = { pos = pos, part = part }
			G.fx("poof", { pos = pos, r = 2, c = Color3.fromRGB(255, 230, 80) })
		end
		local t0 = now()
		G.step(function()
			if not rec.alive or now() - t0 > 15 then
				for _, p in ipairs(peels) do
					if p.part.Parent then
						p.part:Destroy()
					end
				end
				return false
			end
			for _, p in ipairs(peels) do
				if p.part.Parent then
					local e = G.targets(u.team, p.pos, 2.4)[1]
					if e then
						p.part:Destroy()
						G.status(e.u, "stun", 1, 1, u)
						G.knock(e.u, flat(G.pos(e.u) - p.pos) * 45 + Vector3.new(0, 18, 0))
						deal(u, e.u, 8, { pos = p.pos }, rec)
					end
				end
			end
		end, "bucce")
		rec.expires = now() + 15
		rec.life = 15
	end,
}

---------------------------------------------------------------------
-- 9 gatto: veloce, salta addosso, schiva il primo colpo ("8 LIVES")
---------------------------------------------------------------------
SIG.gatto = {
	spec = { atk = "leap" },
	onUnit = function(u)
		u.dodge = 1
		u.speed = math.max(u.speed, 24)
	end,
}

---------------------------------------------------------------------
-- 10 cane: abbaia, poi morde e trascina verso il proprietario
---------------------------------------------------------------------
SIG.cane = {
	onUnit = function(u, rec)
		u.special = {
			every = 4,
			range = 7,
			fn = function(me, t)
				G.fx("status", { model = me.model, name = "bark", time = 0.5 })
				G.after(0.5, function()
					if not me.alive or not t.alive then
						return
					end
					local o = ownerUnitOf(me)
					local toward = o and flat(G.pos(o) - G.pos(t)) or me.facing
					deal(me, t, 8, { pos = G.pos(t) }, rec)
					G.fx("bite", { model = me.model, pos = G.pos(t) })
					G.knock(t, toward * 40 + Vector3.new(0, 10, 0))
				end, "firma cane")
				return true
			end,
		}
	end,
}

---------------------------------------------------------------------
-- 11 robot: linea rossa 0,6 s, poi laser fermo in quella direzione
---------------------------------------------------------------------
SIG.robot = {
	onUnit = function(u, rec)
		u.hp = u.hp * 1.3
		u.maxHp = u.hp
		u.special = {
			every = 4,
			range = 40,
			pause = 1.2,
			fn = function(me, t)
				local from = uPos(me) + Vector3.new(0, me.height * 0.7, 0)
				local to = G.pos(t) + Vector3.new(0, 1, 0)
				local dir = (to - from).Unit
				local tip = from + dir * 45
				G.fx("line", { from = from, to = tip, c = Color3.fromRGB(255, 40, 40), w = 0.15 })
				G.after(0.6, function()
					if not me.alive then
						return
					end
					G.fx("bolt", { from = from, to = tip, c = Color3.fromRGB(255, 60, 60), big = true })
					local list = G.targets(me.team, from, 46)
					for i = 1, #list do
						local o = list[i].u
						if G.segDist(G.pos(o), from, tip) < 3 then
							deal(me, o, 14, { dir = dir, knock = 20, pos = G.pos(o) }, rec)
						end
					end
				end, "firma robot")
				return true
			end,
		}
	end,
}

---------------------------------------------------------------------
-- 12 razzo: ci sali sopra: scatto di 40 studs ed esplosione (mai su chi lo usa)
---------------------------------------------------------------------
SIG.razzo = {
	replaceUse = function(ps, item, w)
		local u = ps.unit
		local dir = flat(aimPos(ps) - u.root.Position)
		G.motion(u, "dash", dir * 90, 0.45)
		G.fx("dash", { model = u.model, c = Color3.fromRGB(255, 150, 60) })
		G.after(0.45, function()
			if not u.alive then
				return
			end
			local pos = u.root.Position + dir * 3
			G.explode(u, pos, 10, 25, { knock = 70, fx = { fire = true } })
			G.fx("impact", { pos = pos, r = 10, c = Color3.fromRGB(255, 140, 50) })
		end, "firma razzo")
		return true
	end,
}

---------------------------------------------------------------------
-- 13 carro armato: torretta lenta, colpo dritto che trapassa, schiaccia a contatto
---------------------------------------------------------------------
SIG.carro_armato = {
	spec = { atk = "tank" },
	onUnit = function(u, rec)
		u.special = {
			every = 3,
			range = 50,
			fn = function(me, t)
				local from = uPos(me) + Vector3.new(0, me.height * 0.6, 0)
				local dir = flat(G.pos(t) - from)
				G.fx("muzzle", { pos = from + dir * 3, c = Color3.fromRGB(255, 200, 80) })
				local hit = {}
				proj(me, from, dir * 75, {
					look = "rocket",
					c = Color3.fromRGB(90, 90, 70),
					size = 1,
					radius = 1.5,
					life = 1,
					pierce = true,
					onHit = function(p, o)
						if not hit[o] then
							hit[o] = true
							deal(me, o, 12, { dir = dir, knock = 35, pos = G.pos(o) }, rec)
						end
						return true
					end,
				})
				return true
			end,
		}
	end,
}

---------------------------------------------------------------------
-- 14 ape: sciame; ogni ape punge una volta (veleno che si rinnova) e muore; un pugno la uccide
---------------------------------------------------------------------
SIG.ape = {
	onUnit = function(u, rec)
		u.hp = 8
		u.maxHp = 8
		u.special = {
			every = 99,
			range = 4,
			fn = function(me, t)
				deal(me, t, 5, { pos = G.pos(t) }, rec)
				G.status(t, "poison", 3, 1, me)
				G.kill(me, nil)
				return true
			end,
		}
	end,
}

---------------------------------------------------------------------
-- 15 unicorno: carica dritto e lascia una scia arcobaleno che cura il proprietario (max 30)
---------------------------------------------------------------------
SIG.unicorno = {
	route = "creature",
	spec = { atk = "charge" },
	onUnit = function(u, rec)
		rec.healed = 0
		local last = 0
		G.step(function()
			if not u.alive then
				return false
			end
			local t = now()
			if t - last >= 0.4 and u.dash then
				last = t
				local at = uPos(u)
				G.fx("poof", { pos = at, r = 2.5, c = Color3.fromHSV((t * 0.7) % 1, 0.6, 1) })
				local t0 = t
				G.step(function()
					if now() - t0 > 4 then
						return false
					end
					local o = ownerUnitOf(u)
					if o and o.alive and rec.healed < 30 and (G.pos(o) - at).Magnitude < 4 then
						rec.healed = rec.healed + 0.3
						G.heal(o, 0.3, u)
					end
				end, "scia arcobaleno")
			end
		end, "unicorno")
	end,
}

---------------------------------------------------------------------
-- 16 tirannosauro: ruggito (cerchio che cresce 0,7 s) che rallenta, poi morso da 25
---------------------------------------------------------------------
SIG.tirannosauro = {
	onUnit = function(u, rec)
		u.special = {
			every = 6,
			range = 14,
			pause = 1.4,
			fn = function(me, t)
				warn(uPos(me), 12, 0.7, Color3.fromRGB(255, 180, 60))
				G.after(0.7, function()
					if not me.alive then
						return
					end
					G.fx("quake", { pos = uPos(me), r = 12 })
					for _, e in ipairs(G.targets(me.team, uPos(me), 12)) do
						G.status(e.u, "slow", 2, 0.5, me)
					end
					local near = G.targets(me.team, uPos(me), 8 + me.radius)[1]
					if near then
						deal(me, near.u, 25, { knock = 40, pos = G.pos(near.u) }, rec)
						G.fx("bite", { model = me.model, pos = G.pos(near.u) })
					end
				end, "firma t rex")
				return true
			end,
		}
	end,
}

---------------------------------------------------------------------
-- 17 pinguino: scivola di pancia e lascia ghiaccio che rallenta (4 s)
---------------------------------------------------------------------
SIG.pinguino = {
	onUnit = function(u, rec)
		u.special = {
			every = 4,
			range = 30,
			fn = function(me, t)
				local dir = flat(G.pos(t) - uPos(me))
				warn(uPos(me) + dir * 8, 3, 0.5, Color3.fromRGB(170, 230, 255))
				G.after(0.5, function()
					if not me.alive then
						return
					end
					me.dash = { dir = dir, t = 0.7, hit = {} }
					for k = 1, 4 do
						local at = uPos(me) + dir * (k * 5)
						G.fx("poof", { pos = at, r = 2.5, c = Color3.fromRGB(200, 240, 255) })
						local t0 = now()
						G.step(function()
							if now() - t0 > 4 then
								return false
							end
							for _, e in ipairs(G.targets(me.team, at, 3)) do
								G.status(e.u, "slow", 1, 0.5, me)
							end
						end, "ghiaccio pinguino")
					end
				end, "firma pinguino")
				return true
			end,
		}
	end,
}

---------------------------------------------------------------------
-- 18 fantasma: 3 s intangibile e trasparente
---------------------------------------------------------------------
SIG.fantasma = {
	onUse = function(ps)
		local u = ps.unit
		u.invulnerable = true
		if u.model then
			u.model:SetAttribute("Invisible", true)
		end
		G.after(3, function()
			u.invulnerable = nil
			if u.model and u.model.Parent then
				u.model:SetAttribute("Invisible", nil)
			end
		end, "firma fantasma")
	end,
}

---------------------------------------------------------------------
-- 19 ninja: fumo dove arrivera' (0,4 s prima), teletrasporto dietro, 3 colpi rapidi
---------------------------------------------------------------------
SIG.guerriero_ninja = {
	onUnit = function(u, rec)
		u.special = {
			every = 4.5,
			range = 30,
			pause = 1,
			fn = function(me, t)
				local tp = G.pos(t)
				local back = t.root and -flat(t.root.CFrame.LookVector) or flat(uPos(me) - tp)
				local dest = G.ground(tp + back * 3)
				G.fx("poof", { pos = dest, r = 3, c = Color3.fromRGB(60, 60, 70) })
				G.after(0.4, function()
					if not me.alive or not t.alive then
						return
					end
					G.fx("poof", { pos = uPos(me), r = 3, c = Color3.fromRGB(60, 60, 70) })
					me.pos = dest
					me.facing = flat(G.pos(t) - dest)
					for k = 0, 2 do
						G.after(k * 0.15, function()
							if me.alive and t.alive then
								deal(me, t, 5, { pos = G.pos(t), knock = k == 2 and 30 or 5 }, rec)
								G.fx("swing", { model = me.model })
							end
						end, "ninja colpo")
					end
				end, "firma ninja")
				return true
			end,
		}
	end,
}

---------------------------------------------------------------------
-- 20 pizza: frisbee boomerang; se torna da te ti cura 10
---------------------------------------------------------------------
SIG.pizza = {
	route = "weapon",
	replaceUse = function(ps, item, w)
		local u = ps.unit
		local from = u.root.Position + Vector3.new(0, 1.5, 0)
		local dir = flat(aimPos(ps) - from)
		local hit = {}
		proj(u, from, dir * 55, {
			look = "card",
			c = Color3.fromRGB(240, 180, 70),
			size = 1.6,
			radius = 1.8,
			life = 2.4,
			back = true,
			spin = 4,
			onHit = function(p, o)
				if not hit[o] then
					hit[o] = true
					deal(u, o, 10, { pos = G.pos(o), knock = 15 }, w)
				end
				return true
			end,
			onEnd = function(p, pos)
				if u.alive and (u.root.Position - pos).Magnitude < 7 then
					G.heal(u, 10, u)
					G.fx("heal", { model = u.model })
				end
			end,
		})
		return true
	end,
}

---------------------------------------------------------------------
-- 21 macchina: fari sulla corsia (0,8 s), poi parte dritta e investe
---------------------------------------------------------------------
SIG.macchina = {
	route = "creature",
	spec = { atk = "bite" },
	onUnit = function(u, rec)
		u.special = {
			every = 5,
			range = 40,
			pause = 1.6,
			fn = function(me, t)
				local dir = flat(G.pos(t) - uPos(me))
				G.fx("line", { from = uPos(me) + Vector3.new(0, 1, 0), to = uPos(me) + dir * 30 + Vector3.new(0, 1, 0), c = Color3.fromRGB(255, 250, 200), w = 3 })
				G.after(0.8, function()
					if not me.alive then
						return
					end
					me.dash = { dir = dir, t = 0.8, hit = {} }
					G.fx("dash", { model = me.model })
					local t0 = now()
					local hit = {}
					G.step(function()
						if not me.alive or now() - t0 > 0.8 then
							return false
						end
						for _, e in ipairs(G.targets(me.team, uPos(me), me.radius + 3)) do
							if not hit[e.u] then
								hit[e.u] = true
								deal(me, e.u, 18, { dir = dir, knock = 85, pos = G.pos(e.u) }, rec)
							end
						end
					end, "macchina investe")
				end, "firma macchina")
				return true
			end,
		}
	end,
}

---------------------------------------------------------------------
-- 22 martello: ogni 2 colpi onda a terra (chi salta la evita)
---------------------------------------------------------------------
local function grounded(o)
	if o.hum then
		return o.hum.FloorMaterial ~= Enum.Material.Air
	end
	return not o.airborne
end

SIG.martello = {
	onUse = function(ps, item, w)
		if not w or w.n % 2 ~= 0 then
			return
		end
		local u = ps.unit
		local at = u.root.Position
		G.fx("quake", { pos = at, r = 12 })
		G.fx("impact", { pos = at, r = 12, c = item.colors[1] })
		for _, e in ipairs(G.targets(u.team, at, 12)) do
			if grounded(e.u) then
				deal(u, e.u, 15, { knock = 40, pos = G.pos(e.u) }, w)
			end
		end
	end,
}

---------------------------------------------------------------------
-- 23 cannone: palle ad arco ogni 2 s; la quarta e' gigante (miccia che brilla)
---------------------------------------------------------------------
SIG.cannone = {
	route = "object",
	spec = { atk = "cast", still = true, castRange = 0, speed = 0 },
	onUnit = function(u, rec)
		local n = 0
		u.special = {
			every = 2,
			range = 60,
			fn = function(me, t)
				n = n + 1
				local giant = n % 4 == 0
				local from = uPos(me) + Vector3.new(0, me.height * 0.6, 0)
				local to = G.ground(G.pos(t))
				local r = giant and 10 or 6
				warn(to, r, 1, giant and Color3.fromRGB(255, 160, 40) or nil)
				proj(me, from, G.arcVel(from, to, 1, 110), {
					look = "ball",
					c = Color3.fromRGB(40, 40, 45),
					size = giant and 2.5 or 1.2,
					gravity = 110,
					life = 3,
					onLand = function(p, pos)
						G.fx("boom", { pos = pos, r = r })
						for _, e in ipairs(G.targets(me.team, pos, r)) do
							deal(me, e.u, giant and 25 or 12, { knock = giant and 70 or 35, pos = G.pos(e.u) }, rec)
						end
					end,
					onHit = function(p, o, pos)
						G.fx("boom", { pos = pos, r = r })
						for _, e in ipairs(G.targets(me.team, pos, r)) do
							deal(me, e.u, giant and 25 or 12, { knock = giant and 70 or 35, pos = G.pos(e.u) }, rec)
						end
						return false
					end,
				})
				G.fx("muzzle", { pos = from, c = Color3.fromRGB(255, 200, 90) })
				return true
			end,
		}
	end,
}

---------------------------------------------------------------------
-- 24 buco nero: dove cade tira tutti (non te) per 3 s, poi scoppia spingendo fuori
---------------------------------------------------------------------
SIG.buco_nero_oggetto = {
	route = "weapon",
	replaceUse = function(ps, item, w)
		local u = ps.unit
		local from = u.root.Position + Vector3.new(0, 2, 0)
		local to = aimPos(ps)
		if (to - from).Magnitude > 40 then
			to = from + (to - from).Unit * 40
		end
		proj(u, from, G.arcVel(from, to, 0.7, 110), {
			look = "ball",
			c = Color3.fromRGB(40, 0, 70),
			size = 1.4,
			gravity = 110,
			life = 4,
			onLand = function(p, pos)
				local center = pos + Vector3.new(0, 1, 0)
				G.fx("vortex", { pos = center, r = 14, time = 3, c = Color3.fromRGB(120, 40, 200) })
				local t0 = now()
				G.step(function()
					local k = now() - t0
					if k > 3 then
						G.fx("nova", { pos = center, r = 14, c = Color3.fromRGB(150, 60, 255) })
						for _, e in ipairs(G.targets(u.team, center, 14)) do
							deal(u, e.u, 15, { knock = 70, dir = flat(G.pos(e.u) - center), pos = G.pos(e.u) }, w)
							G.knock(e.u, flat(G.pos(e.u) - center) * 70 + Vector3.new(0, 25, 0))
						end
						return false
					end
					for _, e in ipairs(G.targets(u.team, center, 14)) do
						local d = center - G.pos(e.u)
						local f = 1 - math.clamp(d.Magnitude / 14, 0, 1)
						G.pull(e.u, flat(d) * (0.35 * f))
					end
				end, "buco nero")
			end,
		})
		return true
	end,
}

---------------------------------------------------------------------
-- 25 ombrello: in mano para i colpi davanti; in aria plana
---------------------------------------------------------------------
SIG.ombrello = {
	route = "weapon",
	replaceUse = function(ps, item, w)
		local u = ps.unit
		u.shield = { t = now() + 1.2, hp = 40, mode = "front" }
		G.fx("buff", { model = u.model, c = item.colors[1] })
		if u.hum and u.hum.FloorMaterial == Enum.Material.Air then
			G.motion(u, "glide", 3)
		end
		return true
	end,
}

---------------------------------------------------------------------
-- 26 calamita: tira; tenendo lo stesso bersaglio 1,2 s gli fa cadere l'arma
---------------------------------------------------------------------
SIG.calamita = {
	onUse = function(ps, item, w)
		local u = ps.unit
		local from = u.root.Position
		local dir = flat(aimPos(ps) - from)
		local t = inCone(u, from, dir, 30, 0.7)[1]
		if not t then
			w.magT = nil
			return
		end
		if w.magT ~= t then
			w.magT = t
			w.magStart = now()
			return
		end
		G.fx("bolt", { from = from + Vector3.new(0, 1, 0), to = G.pos(t), c = Color3.fromRGB(255, 80, 80) })
		if now() - w.magStart >= 1.2 and t.player then
			local tps = G.players[t.player]
			if tps and tps.weapon and G.Ideas then
				G.Ideas.dropWeapon(tps)
				G.notify(t.player, "Your weapon got pulled away!", "warn")
				G.fx("super", { pos = G.pos(t) + Vector3.new(0, 3, 0), text = "DISARMED!" })
			end
			w.magT = nil
		end
	end,
}

---------------------------------------------------------------------
-- 27 paperella: rimbalza 5 volte, 3 danni a rimbalzo
---------------------------------------------------------------------
SIG.paperella = {
	route = "weapon",
	replaceUse = function(ps, item, w)
		local u = ps.unit
		local from = u.root.Position + Vector3.new(0, 2, 0)
		local to = aimPos(ps)
		proj(u, from, G.arcVel(from, to, 0.6, 110), {
			look = "ball",
			c = Color3.fromRGB(255, 220, 40),
			size = 0.9,
			gravity = 110,
			bounce = 5,
			life = 5,
			radius = 1.5,
			onHit = function(p, o)
				deal(u, o, 3, { knock = 10, pos = G.pos(o) }, w)
				return true
			end,
		})
		return true
	end,
}

---------------------------------------------------------------------
-- 28 mucca: cade dal cielo (muggito che spinge), poi scalcia chi sta dietro
---------------------------------------------------------------------
SIG.mucca = {
	route = "big",
	onLand = function(rec, me)
		G.fx("nova", { pos = me.pos, r = 12, c = Color3.fromRGB(255, 255, 255) })
		for _, e in ipairs(G.targets(me.team, me.pos, 12)) do
			G.knock(e.u, flat(G.pos(e.u) - me.pos) * 50 + Vector3.new(0, 15, 0))
		end
		me.atk = "bite"
		me.still = nil
		me.speed = 8
		me.special = {
			every = 2.5,
			range = 8,
			fn = function(u, t)
				local back = -flat(u.facing or Vector3.new(0, 0, -1))
				local d = flat(G.pos(t) - uPos(u))
				if d:Dot(back) < 0.3 then
					return false
				end
				G.fx("dash", { model = u.model })
				G.after(0.5, function()
					if u.alive and t.alive and (G.pos(t) - uPos(u)).Magnitude < 9 then
						deal(u, t, 12, { knock = 65, dir = back, pos = G.pos(t) }, rec)
					end
				end, "calcio mucca")
				return true
			end,
		}
	end,
}

---------------------------------------------------------------------
-- 29 zombie: chi va KO col suo morso diventa uno zombie del proprietario (8 s, 30 vita, max 1)
---------------------------------------------------------------------
SIG.zombie = {
	onUnit = function(u, rec)
		u.special = {
			every = 1.4,
			range = 4,
			fn = function(me, t)
				deal(me, t, 7, { pos = G.pos(t) }, rec)
				G.fx("bite", { model = me.model, pos = G.pos(t) })
				if not t.alive and t.isFighter and not rec.converted then
					rec.converted = true
					local z = G.spawnNpc({
						item = me.item,
						pos = G.pos(t),
						team = me.team,
						owner = me.owner,
						hp = 30,
						speed = 12,
						dmg = 5,
						atk = "bite",
						life = 8,
						scale = 0.8,
						quiet = true,
					})
					z.aggro = 120
					G.fx("poof", { pos = G.pos(t), r = 4, c = Color3.fromRGB(120, 170, 90) })
				end
				return true
			end,
		}
	end,
}

---------------------------------------------------------------------
-- 30 ufo: fluttua; faro sul bersaglio 1 s, se resti nella luce ti solleva e ti lascia cadere
---------------------------------------------------------------------
SIG.ufo = {
	route = "object",
	spec = { atk = "cast", still = true, castRange = 0, speed = 0 },
	onUnit = function(u, rec)
		u.hover = 14
		u.special = {
			every = 5,
			range = 40,
			pause = 2,
			fn = function(me, t)
				local at = G.ground(G.pos(t))
				warn(at, 4, 1, Color3.fromRGB(150, 255, 150))
				G.fx("line", { from = uPos(me) + Vector3.new(0, 14, 0), to = at, c = Color3.fromRGB(170, 255, 170), w = 4 })
				G.after(1, function()
					if not me.alive then
						return
					end
					for _, e in ipairs(G.targets(me.team, at, 4.5)) do
						G.knock(e.u, Vector3.new(0, 85, 0))
						local o = e.u
						G.after(1.1, function()
							if o.alive then
								deal(me, o, 15, { pos = G.pos(o) }, rec)
							end
						end, "ufo caduta")
					end
				end, "firma ufo")
				return true
			end,
		}
	end,
}

---------------------------------------------------------------------
-- FIRME v2 (giudicate dal critico, vedi docs/DESIGN_PVP.md "Firme v2")
---------------------------------------------------------------------
-- un bersaglio non viene ripreso dallo stesso effetto prima di "cd" secondi
local function fresh(bag, key, t, cd)
	bag[key] = bag[key] or {}
	local last = bag[key][t]
	if last and now() - last < cd then
		return false
	end
	bag[key][t] = now()
	return true
end

-- 1 lupo: ululato, i lupi del padrone accelerano (bagliore visibile)
SIG.lupo = {
	onUnit = function(u, rec)
		u.special = {
			every = 10,
			range = 30,
			fn = function(me)
				mark("lupo")
				warn(uPos(me), 6, 0.6, Color3.fromRGB(200, 200, 255))
				G.fx("cast", { model = me.model, c = Color3.fromRGB(200, 200, 255) })
				G.after(0.6, function()
					if not me.alive then
						return
					end
					for _, o in ipairs(G.npcsOf(me.owner)) do
						if o.alive and o.item and o.item.id == "lupo" and (uPos(o) - uPos(me)).Magnitude <= 30 and not o.howled then
							o.howled = true
							local base = o.speed
							o.speed = base * 1.3
							G.fx("status", { model = o.model, name = "haste", time = 3 })
							G.after(3, function()
								o.speed = base
								o.howled = nil
							end, "fine ululato")
						end
					end
				end, "ululato")
				return true
			end,
		}
	end,
}

-- 2 serpente: si avvolge (slow 40% 1,5 s + 3 danni/s), stesso bersaglio ogni 5 s
SIG.serpente = {
	onUnit = function(u, rec)
		u.special = {
			every = 7,
			range = 7,
			fn = function(me, t)
				if not fresh(rec, "coil", t, 5) then
					return false
				end
				warn(G.ground(G.pos(t)), 2.5, 0.6, Color3.fromRGB(120, 200, 80))
				G.after(0.6, function()
					if not me.alive or not t.alive or (G.pos(t) - uPos(me)).Magnitude > 9 then
						return
					end
					G.status(t, "slow", 1.5, 0.6, me)
					for i = 0, 2 do
						G.after(i * 0.5, function()
							if me.alive then
								deal(me, t, 1.5, { pos = G.pos(t), fx = { poison = true } }, rec)
							end
						end, "spire")
					end
				end, "serpente")
				return true
			end,
		}
	end,
}

-- 3 ragno: una ragnatela (raggio 5, 6 s) che rallenta chi ci sta sopra
SIG.ragno = {
	route = "custom",
	custom = function(rec, spot, dir)
		local u = rec.ps.unit
		local pos = G.ground(spot or (u.root.Position + flat(u.root.CFrame.LookVector) * 10))
		local part = G.zonePart(5, Color3.fromRGB(245, 245, 245), "disc", 0.35)
		part.CFrame = CFrame.new(pos + Vector3.new(0, 0.15, 0)) * CFrame.Angles(0, 0, math.rad(90))
		part.Parent = G.Folders.Effects
		G.fx("poof", { pos = pos, r = 5, c = Color3.fromRGB(240, 240, 240) })
		mark("ragno")
		local t0 = now()
		G.step(function()
			if now() - t0 > 6 then
				if part.Parent then
					part:Destroy()
				end
				return false
			end
			for _, e in ipairs(G.targets(u.team, pos, 5)) do
				G.status(e.u, "slow", 0.3, 0.6, u)
			end
		end, "ragnatela")
		rec.expires = now() + 6
		rec.life = 6
	end,
}

-- 4 scheletro: cade in un mucchio di ossa (15 HP); se nessuno lo rompe si rimonta (una volta)
SIG.scheletro = {
	onUnit = function(u, rec)
		if u.isBones or u.reassembled then
			return
		end
		local old = u.onDeath
		u.onDeath = function(me, killer)
			if old then
				old(me, killer)
			end
			if rec.bonesUsed then
				return
			end
			rec.bonesUsed = true
			local at = uPos(me)
			local pile = G.spawnNpc({ item = me.item, pos = at, team = me.team, owner = me.owner, hp = 15, speed = 0, dmg = 0, atk = "cast", still = true, castRange = 0, life = 3, scale = 0.45, quiet = true })
			if not pile then
				return
			end
			pile.isBones = true
			mark("scheletro")
			G.fx("super", { pos = at + Vector3.new(0, 3, 0), text = "RATTLE...", c = Color3.fromRGB(235, 230, 210) })
			G.after(2.5, function()
				if not pile.alive then
					return
				end
				G.dismissNpc(pile)
				local back = G.spawnNpc({ item = me.item, pos = at, team = me.team, owner = me.owner, hp = math.floor((me.maxHp or 100) * 0.5), speed = me.speed, dmg = me.dmg, atk = me.atk or "bite", life = 10, quiet = true })
				if back then
					back.reassembled = true
					back.aggro = 120
					G.fx("poof", { pos = at, r = 4, c = Color3.fromRGB(235, 230, 210) })
				end
			end, "ossa")
		end
	end,
}

-- 5 vampiro: morso 8, una sfera rossa vola al padrone e lo cura di 4 (max 24)
SIG.vampiro = {
	onUnit = function(u, rec)
		u.special = {
			every = 2.5,
			range = 4.5,
			fn = function(me, t)
				local done = deal(me, t, 8, { pos = G.pos(t) }, rec)
				G.fx("bite", { model = me.model, pos = G.pos(t) })
				local owner = ownerUnitOf(me)
				if done > 0 and owner and owner.alive and (rec.vHeal or 0) < 24 then
					rec.vHeal = (rec.vHeal or 0) + 4
					local from = G.pos(t) + Vector3.new(0, 2, 0)
					local to = G.pos(owner)
					local dist = (to - from).Magnitude
					proj(me, from, (to - from).Unit * 40, {
						look = "ball",
						c = Color3.fromRGB(220, 30, 50),
						size = 0.8,
						life = math.max(0.1, dist / 40),
						onHit = function()
							return true
						end,
						onEnd = function()
							if owner.alive then
								G.heal(owner, 4, me)
							end
						end,
					})
				end
				return true
			end,
		}
	end,
}

-- 6 mago: elementi in ordine fisso, sfera sopra la testa 1 s prima, disco 0,6 s, 10 danni
local MAGE_ORDER = { "fire", "ice", "shock", "water" }
SIG.mago = {
	onUnit = function(u, rec)
		local i = 0
		u.special = {
			every = 6,
			range = 35,
			pause = 1.6,
			fn = function(me, t)
				i = i % 4 + 1
				local el = MAGE_ORDER[i]
				local col = G.Elementi.COLOR[el] or Color3.fromRGB(200, 120, 255)
				G.fx("cast", { model = me.model, c = col })
				G.after(1, function()
					if not me.alive or not t.alive then
						return
					end
					local at = G.ground(G.pos(t))
					warn(at, 4, 0.6, col)
					G.after(0.6, function()
						if not me.alive then
							return
						end
						G.fx("impact", { pos = at, r = 4, c = col })
						for _, e in ipairs(G.targets(me.team, at, 4)) do
							local fx = {}
							fx[el] = true
							deal(me, e.u, 10, { fx = fx, pos = at }, rec)
						end
					end, "mago colpo")
				end, "mago sfera")
				return true
			end,
		}
	end,
}

-- 7 cavaliere: scudo davanti 2 s (assorbe), poi colpo di scudo 8 + spinta
SIG.cavaliere = {
	onUnit = function(u, rec)
		u.special = {
			every = 8,
			range = 8,
			fn = function(me, t)
				me.shield = { t = now() + 2, hp = 25, mode = "front" }
				G.fx("status", { model = me.model, name = "shield", time = 2 })
				local dir = flat(G.pos(t) - uPos(me))
				warn(uPos(me) + dir * 4, 3.5, 0.6, Color3.fromRGB(200, 220, 255))
				G.after(0.6, function()
					if not me.alive then
						return
					end
					for _, o in ipairs(inCone(me, uPos(me), dir, 7, 0.4)) do
						deal(me, o, 8, { dir = dir, knock = 45, pos = G.pos(o) }, rec)
					end
					G.fx("swing", { model = me.model, c = Color3.fromRGB(200, 220, 255) })
				end, "colpo di scudo")
				return true
			end,
		}
	end,
}

-- 8 alieno: raggio rimpicciolente (linea 0,6 s, chi resta sul punto: shrink 3 s + 6)
SIG.alieno = {
	onUnit = function(u, rec)
		u.special = {
			every = 9,
			range = 30,
			fn = function(me, t)
				local at = G.pos(t)
				local from = uPos(me) + Vector3.new(0, me.height * 0.7, 0)
				G.fx("line", { from = from, to = at, c = Color3.fromRGB(120, 255, 120), w = 1 })
				warn(G.ground(at), 3.5, 0.6, Color3.fromRGB(120, 255, 120))
				G.after(0.6, function()
					if not me.alive then
						return
					end
					for _, e in ipairs(G.targets(me.team, at, 3.5)) do
						G.status(e.u, "shrink", 3, 1, me)
						deal(me, e.u, 6, { pos = G.pos(e.u) }, rec)
					end
					G.fx("impact", { pos = at, r = 3.5, c = Color3.fromRGB(120, 255, 120) })
				end, "raggio alieno")
				return true
			end,
		}
	end,
}

-- 9 coniglio: salto ad arco con l'ombra a terra 0,5 s, 6 danni
SIG.coniglio = {
	onUnit = function(u, rec)
		u.hp = math.min(u.hp or 30, 30)
		u.maxHp = math.min(u.maxHp or 30, 30)
		u.special = {
			every = 4,
			range = 14,
			fn = function(me, t)
				local at = G.ground(G.pos(t))
				warn(at, 4, 0.5, Color3.fromRGB(40, 40, 40))
				me.vel = (at - uPos(me)) / 0.5 + Vector3.new(0, 25, 0)
				me.vel = Vector3.new(me.vel.X, 25, me.vel.Z)
				me.airborne = true
				G.after(0.5, function()
					if not me.alive then
						return
					end
					G.fx("impact", { pos = at, r = 4, c = Color3.fromRGB(255, 255, 255) })
					for _, e in ipairs(G.targets(me.team, at, 4)) do
						deal(me, e.u, 6, { knock = 20, pos = at }, rec)
					end
				end, "salto coniglio")
				return true
			end,
		}
	end,
}

-- 10 gallina (creatura): ogni 5 s un uovo che traballa 1 s e diventa un pulcino (max 2 vivi)
SIG.gallina = {
	onUnit = function(u, rec)
		if u.isChick then
			return
		end
		rec.chicks = rec.chicks or {}
		u.special = {
			every = 5,
			range = 25,
			fn = function(me, t)
				local alive = 0
				for _, c in ipairs(rec.chicks) do
					if c.alive then
						alive = alive + 1
					end
				end
				if alive >= 2 then
					return false
				end
				local at = G.ground(uPos(me) + flat(G.pos(t) - uPos(me)) * 3)
				warn(at, 3, 1, Color3.fromRGB(255, 245, 220))
				G.fx("poof", { pos = at, r = 1.5, c = Color3.fromRGB(255, 250, 235) })
				G.after(1, function()
					if not me.alive then
						return
					end
					local c = G.spawnNpc({ item = me.item, pos = at, team = me.team, owner = me.owner, hp = 15, speed = 20, dmg = 3, atk = "bite", life = 5, scale = 0.4, quiet = true })
					if c then
						c.isChick = true
						mark("gallina")
						c.aggro = 60
						rec.chicks[#rec.chicks + 1] = c
					end
				end, "uovo")
				return true
			end,
		}
	end,
}

-- 11 orso: letargo sotto il 30%: dorme 3 s (danni x1,5 se colpito), poi +30 HP. Una volta
SIG.orso = {
	onUnit = function(u, rec)
		u.special = {
			every = 0.5,
			range = 200,
			fn = function(me)
				if me.slept or G.getHp(me) > (me.maxHp or 100) * 0.3 then
					return false
				end
				me.slept = true
				mark("orso")
				me.sleepBonus = 1.5
				G.status(me, "sleep", 3, 1, me)
				me.sleepSince = now()
				G.fx("super", { pos = uPos(me) + Vector3.new(0, me.height + 1, 0), text = "Zzz", c = Color3.fromRGB(170, 190, 255) })
				G.after(3, function()
					if me.alive then
						me.sleepBonus = nil
						if G.has(me, "sleep") then
							G.heal(me, 30, me)
						end
					end
				end, "letargo")
				return true
			end,
		}
	end,
}

-- 12 polpo (creatura): ogni 6 s una macchia d'inchiostro: blind 1,5 s (stesso bersaglio ogni 5 s)
SIG.polpo = {
	onUnit = function(u, rec)
		u.special = {
			every = 6,
			range = 30,
			fn = function(me, t)
				local from = uPos(me) + Vector3.new(0, me.height * 0.6, 0)
				local to = G.ground(G.pos(t))
				warn(to, 3, 0.7, Color3.fromRGB(40, 40, 60))
				proj(me, from, G.arcVel(from, to, 0.7, 110), {
					look = "ball",
					c = Color3.fromRGB(20, 20, 30),
					size = 1.2,
					gravity = 110,
					life = 3,
					onLand = function(p, pos)
						G.fx("poof", { pos = pos, r = 3, c = Color3.fromRGB(15, 15, 25) })
						for _, e in ipairs(G.targets(me.team, pos, 3)) do
							if fresh(rec, "ink", e.u, 5) then
								G.status(e.u, "blind", 1.5, 1, me)
							end
							deal(me, e.u, 4, { pos = pos }, rec)
						end
					end,
				})
				return true
			end,
		}
	end,
}

-- 13 pistola: caricatore da 6, ricarica 1,2 s con clic; l'ultimo colpo e' doppio (scia d'oro)
SIG.pistola = {
	onUse = function(ps, item, w)
		if not w or w.n % 6 ~= 0 then
			return
		end
		local u = ps.unit
		local from = u.root.Position + Vector3.new(0, 1.5, 0)
		local dir = (aimPos(ps) - from).Unit
		proj(u, from, dir * 200, {
			look = "laser",
			c = Color3.fromRGB(255, 210, 60),
			size = 1,
			radius = 1,
			life = 0.8,
			onHit = function(p, o)
				deal(u, o, item.d, { dir = flat(dir), pos = G.pos(o) }, w)
				return false
			end,
		})
		item.ready = now() + 1.2
		G.fx("super", { pos = u.root.Position + Vector3.new(0, 4, 0), text = "RELOAD", c = Color3.fromRGB(255, 210, 60) })
	end,
}

-- 14 arco: tenere la corda tesa 1 s (non tirare) rende il colpo dopo carico: +50% e trapassa 2
SIG.arco = {
	onUse = function(ps, item, w)
		if not w then
			return
		end
		local t = now()
		local charged = w.lastShot and (t - w.lastShot) >= 1 + (item.cd or 0)
		w.lastShot = t
		if not charged then
			return
		end
		local u = ps.unit
		local from = u.root.Position + Vector3.new(0, 1.5, 0)
		local dir = (aimPos(ps) - from).Unit
		local n = 0
		local hit = {}
		G.fx("cast", { model = u.model, c = Color3.fromRGB(255, 240, 150) })
		proj(u, from, dir * 160, {
			look = "laser",
			c = Color3.fromRGB(255, 240, 150),
			size = 1.4,
			radius = 1.2,
			life = 1,
			pierce = true,
			onHit = function(p, o)
				if hit[o] or n >= 2 then
					return true
				end
				hit[o] = true
				n = n + 1
				deal(u, o, item.d * 0.5, { dir = flat(dir), pos = G.pos(o) }, w)
				return true
			end,
		})
	end,
}

-- 15 scudo: parata di 0,6 s all'alzata (il colpo torna indietro al 70%), una ogni 3 s
SIG.scudo = {
	onUse = function(ps, item)
		local u = ps.unit
		if not u or (u.parryReady and now() < u.parryReady) then
			return
		end
		u.parryUntil = now() + 0.6
		mark("scudo")
		u.parryReady = now() + 3
		G.fx("impact", { pos = u.root.Position, r = 3, c = Color3.fromRGB(150, 220, 255) })
	end,
}

-- 16 torta: in faccia (confuse 1 s, ogni 5 s), 8 danni, rimbalza su un secondo entro 10 (5 danni)
SIG.torta = {
	route = "weapon",
	replaceUse = function(ps, item, w)
		local u = ps.unit
		local from = u.root.Position + Vector3.new(0, 2, 0)
		local dir = (aimPos(ps) - from).Unit
		local col = item.colors[1]
		proj(u, from, dir * 70, {
			look = "ball",
			c = col,
			size = 1.2,
			radius = 1.5,
			life = 1.5,
			gravity = 20,
			onHit = function(p, o, pos)
				G.fx("poof", { pos = G.pos(o), r = 3, c = Color3.fromRGB(255, 250, 240) })
				if fresh(w, "pie", o, 5) then
					G.status(o, "confuse", 1, 1, u)
				end
				deal(u, o, 8, { pos = G.pos(o) }, w)
				local best, bd = nil, 10
				for _, e in ipairs(G.targets(u.team, G.pos(o), 10)) do
					local d = (G.pos(e.u) - G.pos(o)).Magnitude
					if e.u ~= o and d < bd then
						best, bd = e.u, d
					end
				end
				if best then
					local f2 = G.pos(o) + Vector3.new(0, 2, 0)
					proj(u, f2, (G.pos(best) - f2).Unit * 50, {
						look = "ball",
						c = col,
						size = 0.9,
						radius = 1.5,
						life = 0.6,
						onHit = function(p2, o2)
							if o2 ~= o then
								deal(u, o2, 5, { pos = G.pos(o2) }, w)
								G.fx("poof", { pos = G.pos(o2), r = 2.5, c = Color3.fromRGB(255, 250, 240) })
								return false
							end
							return true
						end,
					})
				end
				return false
			end,
		})
		return true
	end,
}

-- 17 frigorifero: lanciato, si apre all'arrivo: disco gelido 0,6 s, slow 50% 2 s + 8 ghiaccio
SIG.frigorifero = {
	route = "weapon",
	replaceUse = function(ps, item, w)
		local u = ps.unit
		local from = u.root.Position + Vector3.new(0, 2, 0)
		local to = G.ground(aimPos(ps))
		warn(to, 6, 0.8, Color3.fromRGB(160, 220, 255))
		proj(u, from, G.arcVel(from, to, 0.8, 110), {
			look = "ball",
			c = item.colors[1],
			size = 1.8,
			gravity = 110,
			life = 3,
			onLand = function(p, pos)
				G.fx("impact", { pos = pos, r = 6, c = Color3.fromRGB(170, 230, 255) })
				for _, e in ipairs(G.targets(u.team, pos, 6)) do
					G.status(e.u, "slow", 2, 0.5, u)
					deal(u, e.u, 8, { fx = { ice = true }, pos = pos }, w)
				end
			end,
		})
		return true
	end,
}

-- 18 aspirapolvere: 3 s di risucchio a cono (piccole evocazioni tirate e 5 danni/s), poi sputa
-- una palla da 6 per ogni cosa risucchiata (max 4) dopo una linea d'avviso di 0,6 s
SIG.aspirapolvere = {
	replaceUse = function(ps, item, w)
		local u = ps.unit
		if w.sucking then
			return true
		end
		w.sucking = true
		local got = {}
		local count = 1
		local t0 = now()
		G.fx("cast", { model = u.model, c = Color3.fromRGB(200, 200, 220) })
		G.step(function()
			if not u.alive or now() - t0 > 3 then
				return false
			end
			local dir = flat(u.root.CFrame.LookVector)
			for _, o in ipairs(inCone(u, u.root.Position, dir, 12, 0.6)) do
				if not o.isFighter and (o.maxHp or 100) <= 30 then
					o.vel = (u.root.Position - G.pos(o)).Unit * 12
					o.airborne = true
					if not got[o] then
						got[o] = true
						count = math.min(4, count + 1)
					end
					deal(u, o, 0.4, { pos = G.pos(o) }, w)
				end
			end
		end, "aspirapolvere")
		G.after(3, function()
			if not u.alive then
				w.sucking = nil
				return
			end
			local from = u.root.Position + Vector3.new(0, 1.5, 0)
			local dir = flat(aimPos(ps) - from)
			G.fx("line", { from = from, to = from + dir * 30, c = Color3.fromRGB(220, 220, 240), w = 1 })
			G.after(0.6, function()
				w.sucking = nil
				if not u.alive then
					return
				end
				for i = 1, count do
					G.after((i - 1) * 0.15, function()
						proj(u, u.root.Position + Vector3.new(0, 1.5, 0), dir * 80, {
							look = "ball",
							c = Color3.fromRGB(150, 140, 130),
							size = 1,
							radius = 1.5,
							life = 1,
							onHit = function(p, o)
								deal(u, o, 6, { dir = dir, knock = 15, pos = G.pos(o) }, w)
								return false
							end,
						})
					end, "sputo")
				end
			end, "aspirapolvere sputa")
		end, "aspirapolvere fine")
		return true
	end,
}

-- 19 palla_di_neve: rotola e cresce in 3 scatti in 1,5 s (x1,3): da 8 a 18 danni + spinta
SIG.palla_di_neve = {
	route = "weapon",
	replaceUse = function(ps, item, w)
		local u = ps.unit
		local from = G.ground(u.root.Position) + Vector3.new(0, 1, 0)
		local dir = flat(aimPos(ps) - from)
		local t0 = now()
		local p
		p = proj(u, from + dir * 3, dir * 30, {
			look = "ball",
			c = Color3.fromRGB(245, 250, 255),
			size = 1,
			radius = 1.3,
			life = 1.6,
			onHit = function(pp, o)
				local steps = math.min(3, math.floor((now() - t0) / 0.5))
				local dmg = math.min(18, 8 * (1.3 ^ steps))
				deal(u, o, dmg, { dir = dir, knock = 15 + steps * 8, pos = G.pos(o), fx = { ice = true } }, w)
				G.fx("poof", { pos = G.pos(o), r = 2 + steps, c = Color3.fromRGB(245, 250, 255) })
				return false
			end,
		})
		for i = 1, 3 do
			G.after(i * 0.5, function()
				if p and not p.dead and p.visual and p.visual:IsA("BasePart") then
					p.visual.Size = p.visual.Size * 1.3
					p.radius = p.radius * 1.3
				end
			end, "palla cresce")
		end
		return true
	end,
}

-- 20 albero: lascia cadere 3 mele in 10 s (10 HP ciascuna): le raccoglie CHIUNQUE
SIG.albero = {
	onLand = function(rec, unit)
		local base = uPos(unit)
		for i = 1, 3 do
			G.after(i * 3, function()
				if not rec.alive and not unit.alive then
					return
				end
				local a = math.random() * math.pi * 2
				local pos = G.ground(base + Vector3.new(math.cos(a) * 5, 0, math.sin(a) * 5))
				local apple = G.zonePart(0.7, Color3.fromRGB(220, 40, 40), "ball", 0)
				apple.Material = Enum.Material.SmoothPlastic
				apple.CFrame = CFrame.new(pos + Vector3.new(0, 0.7, 0))
				apple.Parent = G.Folders.Effects
				mark("albero")
				G.fx("poof", { pos = pos, r = 1.5, c = Color3.fromRGB(220, 40, 40) })
				local t0 = now()
				G.step(function()
					if not apple.Parent or now() - t0 > 12 then
						if apple.Parent then
							apple:Destroy()
						end
						return false
					end
					for k = 1, #G.units do
						local o = G.units[k]
						if o and o.isFighter and o.alive and (G.pos(o) - pos).Magnitude < 3 then
							apple:Destroy()
							G.heal(o, 10, o)
							return false
						end
					end
				end, "mela")
			end, "mela cade")
		end
	end,
}

-- mosse firma degli oggetti stella (Server/Firme/<id>, fatte con Server/Scena): vincono su SIG
local FIRME = {}
Signatures.FIRME = FIRME
Signatures.firmeCount = 0

function Signatures.get(item)
	if not item or item.mystery then
		return nil
	end
	return FIRME[item.id] or SIG[item.id]
end

local function loadFirme(folder)
	if not folder or not G.Scena then
		return
	end
	for _, m in ipairs(folder:GetChildren()) do
		if m:IsA("ModuleScript") then
			local ok, f = pcall(require, m)
			if ok and type(f) == "function" then
				local ok2, sig = pcall(f, G, G.Scena)
				if ok2 and type(sig) == "table" then
					sig.firma = true
					FIRME[m.Name] = sig
					Signatures.firmeCount = Signatures.firmeCount + 1
				else
					G.report("mossa firma " .. m.Name, sig)
				end
			else
				G.report("mossa firma " .. m.Name, f)
			end
		end
	end
end

function Signatures.init(g)
	G = g
	loadFirme(script.Parent:FindFirstChild("Firme"))
	G.FirmeCount = Signatures.firmeCount
end

return Signatures
