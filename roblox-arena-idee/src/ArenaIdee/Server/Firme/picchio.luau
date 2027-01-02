-- PICCHIO (stella F, melee): becca a raffica come sempre, ma ogni tanto fa il boscaiolo. Accanto al
-- nemico spunta dal terreno un tronco con la chioma; il picchio ci si aggrappa e lo becca alla base
-- "TOC TOC TOC" tra le schegge, mentre a terra si accende la striscia dove cadra'. "ATTENTI AL TRONCO!":
-- l'albero si abbatte sul nemico e lo stordisce, poi si spacca in ciocchi e il picchio fa "TOC!" fiero.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local BARK = Color3.fromRGB(120, 80, 45)
	local LEAF = Color3.fromRGB(70, 160, 60)
	local RED = Color3.fromRGB(230, 50, 40)

	local function fell(me, t, rec)
		local model = me.model
		if me.busy or not (model and model.Parent and t and t.alive and S.alive(rec)) then
			return false
		end
		local item = rec.item
		local k = S.mul(item)
		local c = G.fxColor(item.fx, RED)
		local sz = math.clamp(item.size or 1, 0.8, 1.6)
		local L = 12 * sz
		me.busy = true
		S.hold(me, 3)
		-- mira bloccata: il tronco nasce dall'altra parte del nemico e cade verso di lui
		local P = S.ground(G.pos(t))
		local away = G.flatDir(G.pos(me), P)
		local B = S.ground(P + away * (L * 0.55))
		local fd = G.flatDir(B, P)
		local base = CFrame.lookAt(B, B + fd)
		local trunk = S.part({ size = Vector3.new(1.6 * sz, L, 1.6 * sz), color = item.colors[3] or BARK, mat = "Wood", life = 3.4 })
		local crown = S.part({ shape = "Ball", size = Vector3.new(5, 5, 5) * sz, color = LEAF, mat = "Grass", life = 3.4 })
		local ang = 0
		local rise = 0
		local function put()
			if not trunk.Parent then
				return
			end
			local cf = base * CFrame.Angles(-ang, 0, 0) * CFrame.new(0, L * (rise - 0.5), 0)
			trunk.CFrame = cf
			crown.CFrame = cf * CFrame.new(0, L * 0.5 + 1.2 * sz, 0)
		end
		S.fx("uproot", { pos = B, r = 2 })
		S.anim(0.35, function(a)
			rise = S.ease.back(a)
			put()
		end)
		-- il picchio vola alla base del tronco
		local from = me.pos
		local perch = S.ground(B - fd * 1.6)
		S.anim(0.35, function(a)
			if me.alive then
				me.pos = S.ground(from:Lerp(perch, S.ease.out(a)))
				me.hover = 2.5
				me.facing = fd
			end
		end)
		local strip = S.part({ size = Vector3.new(2.6 * sz, 0.1, L), color = c, neon = true, transp = 0.5, life = 1.4,
			cf = S.face(B + fd * (L / 2) + UP * 0.08, fd) })
		S.say(model, "TOC TOC TOC!", item.colors[1] or RED, 1)
		-- beccate: la testa va avanti e indietro, schegge di legno
		for i = 0, 5 do
			G.after(0.4 + i * 0.15, function()
				if me.alive and model.Parent then
					S.pose(model, "Head", CFrame.Angles(math.rad((i % 2 == 0) and 35 or -5), 0, 0), 0.07)
					if i % 2 == 0 then
						S.show("props", B + UP * 2, { mode = "cube", c = BARK, n = 3, size = 0.3 })
					end
				end
			end, "picchio")
		end
		G.after(1.0, function()
			if trunk.Parent then
				S.show("label", B + UP * (L + 2), { tx = "ATTENTI AL TRONCO!", c = c, size = 0.9 })
			end
		end, "picchio")
		-- l'albero cade
		G.after(1.3, function()
			S.remove(strip)
			if not (S.alive(rec) and trunk.Parent) then
				me.busy = nil
				return
			end
			if model.Parent then
				S.pose(model, "Head", CFrame.new(), 0.2)
			end
			S.anim(0.35, function(a)
				ang = (math.pi / 2) * a * a
				put()
			end, function()
				local tip = B + fd * L
				S.shake(B + fd * (L / 2), 1.2)
				S.show("label", B + fd * (L / 2) + UP * 4, { tx = "SCRAAAC!", c = BARK, size = 1.1 })
				S.fx("thud", { pos = tip, r = 3 })
				local seen = {}
				S.sweep(me, B + UP, tip + UP, 1.8 * sz, 9 * k, { knock = 20, stun = 0.8, fx = item.fx, bag = rec }, seen)
				S.hit(me, tip, 3 * sz, 3 * k, { knock = 25, up = 10, fx = item.fx, bag = rec, skip = seen })
			end)
		end, "picchio")
		-- ciocchi e finale
		G.after(2.4, function()
			me.busy = nil
			if trunk.Parent then
				S.show("props", trunk.Position, { mode = "cyl", c = BARK, n = 6, size = 0.8 })
				S.fx("poof", { pos = trunk.Position, r = 3 })
				S.remove(trunk)
				S.remove(crown)
			end
			if me.alive and model.Parent then
				S.say(model, "TOC! PERFETTO.", item.colors[1] or RED, 0.9)
			end
		end, "picchio")
		return true
	end

	return {
		onUnit = function(u, rec)
			u.special = {
				every = 6,
				range = 26,
				pause = 0.6,
				next = G.now() + 0.5,
				fn = function(me, t)
					return fell(me, t, rec)
				end,
			}
		end,
	}
end
