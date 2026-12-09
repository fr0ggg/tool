-- LIBRO MALEDETTO (stella L, summon): i due libri con i denti che inseguono e mordono restano. Ogni tanto
-- uno si comporta come un cagnolino: "BAU! BAU!", e si mette a SCAVARE sfogliandosi a tutta velocita'.
-- I pezzetti di carta schizzano addosso al nemico a due ondate (il cerchio e' l'avviso). Poi "TROVATO!":
-- dalle pagine salta fuori un OSSO, il libro lo lancia in alto e l'osso cade in testa al nemico, "TOC!",
-- avvelenandolo un pochino. Il libro scodinzola col segnalibro: "RIPORTAMELO!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local PAPER = Color3.fromRGB(245, 238, 215)

	local function scraps(me, P, n, c2)
		local from = me.pos + UP * 1.5
		for i = 1, n do
			local a = i * math.pi * 2 / n + math.random() * 0.5
			local to = P + Vector3.new(math.cos(a), 0, math.sin(a)) * (1 + math.random() * 2) + UP * 0.3
			local s = S.part({ size = Vector3.new(0.7, 0.08, 0.9), color = (i % 2 == 0) and c2 or PAPER, life = 1.2, cf = CFrame.new(from) })
			S.fly(s, from, to, 0.4, 3 + i * 0.4, function()
				S.fade(s, 0.4)
			end, 2)
		end
	end

	local function play(me, target, rec)
		local u = S.owner(rec)
		if not (S.alive(rec) and u and u.alive and me.alive and me.model) then
			return false
		end
		local item = rec.item
		local k = S.mul(item)
		local cB = item.colors[1] or Color3.fromRGB(90, 55, 35)
		local cP = item.colors[2] or Color3.fromRGB(120, 220, 80)
		local cO = item.colors[3] or Color3.fromRGB(240, 235, 215)
		local c = G.fxColor(item.fx, cP)
		local P = S.ground(G.pos(target))
		S.hold(me, 3.2)
		S.say(me.model, "BAU! BAU!", cP, 0.8)
		print("DBG start", G.now())
		-- il segnalibro-codina che scodinzola
		local tail = S.part({ size = Vector3.new(0.3, 1.6, 0.1), color = Color3.fromRGB(220, 40, 60), mat = "Fabric", life = 3.2 })
		S.loop(function(dt, t)
			if not (tail.Parent and me.alive) then
				return false
			end
			local back = -(me.facing or Vector3.new(0, 0, -1))
			tail.CFrame = CFrame.new(me.pos + back * 1.2 + UP * 1.2) * CFrame.Angles(0, 0, math.sin(t * 18) * 0.6)
			return t < 3.1
		end, 3.2)
		local function wave(t0, dmg)
			G.after(t0, function()
				if S.alive(rec) then
					S.warn(P, 3.5, 0.9, c)
				end
			end, "libro avviso")
			G.after(t0 + 0.5, function()
				if S.alive(rec) and me.alive then
					S.show("label", me.pos + UP * 4, { tx = "SCAV SCAV!", c = cB, size = 0.9 })
					scraps(me, P, 5, cP)
				end
			end, "libro scava")
			G.after(t0 + 0.9, function()
				if S.alive(rec) and u.alive then
					S.fx("poof", { c = PAPER, pos = P, r = 3 })
					S.hit(u, P, 3.5, dmg * k, { knock = 5, fx = item.fx, bag = rec })
				end
			end, "libro carta")
		end
		wave(0.05, 3)
		wave(0.75, 3)
		G.after(1.6, function()
			print("DBG osso", S.alive(rec), me.alive, me.model ~= nil, G.now())
			if not (S.alive(rec) and me.alive and me.model) then
				return
			end
			S.say(me.model, "TROVATO!", cP, 0.8)
			if target and target.alive then
				P = S.ground(G.pos(target))
			end
			local ok, bone = pcall(S.prop, "bone", "bone", { cO, cO, cO }, 1.8)
			if not ok or not bone then
				bone = S.part({ size = Vector3.new(0.5, 0.5, 2), color = cO })
			end
			S.remove(bone, 2.2)
			local from = me.pos + UP * 2
			local to = P + UP * 3.6
			S.warn(P, 3, 0.9, c)
			S.fly(bone, from, to, 0.9, 9, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				print("DBG toc", (G.pos(target) - P).Magnitude, G.now())
				S.show("label", P + UP * 6.5, { tx = "TOC!", c = cO, size = 1.3 })
				S.fx("thud", { pos = P, r = 3 })
				S.hit(u, P, 3, 8 * k, { knock = 8, up = 6, stun = 0.6, fx = item.fx, bag = rec })
				if bone.Parent then
					S.fly(bone, to, S.ground(P + Vector3.new(2, 0, 1)) + UP * 0.4, 0.4, 2, function()
						S.fade(bone, 0.4)
					end, 1)
				end
			end, 3)
		end, "libro osso")
		G.after(2.7, function()
			if me.alive and me.model then
				S.say(me.model, "RIPORTAMELO!", cP, 0.8)
			end
		end, "libro riporta")
		return true
	end

	return {
		onUnit = function(u, rec)
			rec.lmN = (rec.lmN or 0) + 1
			if rec.lmN ~= 1 then
				return
			end
			u.special = {
				every = 7,
				range = 40,
				pause = 3.2,
				next = G.now() + 0.4,
				fn = function(me, t)
					return play(me, t, rec)
				end,
			}
		end,
	}
end
