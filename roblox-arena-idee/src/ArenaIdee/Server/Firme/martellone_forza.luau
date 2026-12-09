-- GIOCO DEL MARTELLO (stella M, melee): le martellate che fanno "DIIIN!" restano. Al primo colpo e poi
-- ogni terzo, accanto a te spunta la torre del luna park con la scala dei punti e la campana in cima:
-- "QUANTO SEI FORTE?". Picchi sulla pedana e il dischetto sale: "DEBOLUCCIO...", "MICA MALE!",
-- "FORTISSIMO!"... "DIIIN!" cosi' forte che la campana si stacca dalla torre: "OPS!". Vola ad arco e
-- ricade proprio sul nemico (il cerchio rosso e' l'avviso): "DOOONG!", stordito dal rintocco.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local GOLD = Color3.fromRGB(245, 200, 60)
	local WORDS = { "DEBOLUCCIO...", "MICA MALE!", "FORTISSIMO!" }
	local H = 12

	local function tower(ps, item, w)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local e = S.enemy(u, 45)
		if not e then
			return
		end
		local k = S.mul(item)
		local cR = item.colors[1] or Color3.fromRGB(220, 45, 45)
		local cL = item.colors[2] or Color3.fromRGB(170, 120, 70)
		local c = G.fxColor(item.fx, cR)
		local P = S.ground(G.pos(e))
		local A = S.ground(G.pos(u))
		local d = G.flatDir(A, P)
		if d.Magnitude < 0.1 then
			d = S.dir(u)
		end
		local side = Vector3.new(-d.Z, 0, d.X)
		local T = A + side * 4
		local L = 2.8
		local all = {}
		all[1] = S.part({ size = Vector3.new(1.4, H, 0.6), color = cL, mat = "Wood", life = L, cf = S.face(T + UP * (H / 2), d) })
		for i = 1, 3 do
			all[#all + 1] = S.part({ size = Vector3.new(1.6, 0.5, 0.7), color = (i == 3) and cR or GOLD, neon = true, life = L, cf = S.face(T + UP * (i * 3), d) })
		end
		all[#all + 1] = S.part({ size = Vector3.new(3, 0.5, 3), color = cR, life = L, cf = CFrame.new(T + UP * 0.25) })
		local puck = S.part({ size = Vector3.new(1, 0.6, 1), color = Color3.fromRGB(40, 40, 45), mat = "Metal", life = L })
		all[#all + 1] = puck
		local okB, bell = pcall(S.prop, "bell", "bell", { GOLD, GOLD, cL }, 2)
		if not okB or not bell then
			bell = S.part({ shape = "Ball", size = Vector3.new(2, 2, 2), color = GOLD, mat = "Metal" })
		end
		S.remove(bell, L)
		local top = T + UP * (H + 1.2)
		S.place(bell, CFrame.new(top))
		S.fx("build", { c = cR, pos = T, r = 3 })
		S.say(top + UP * 2, "QUANTO SEI FORTE?", GOLD, 0.7)
		S.anim(0.6, function(a)
			puck.CFrame = S.face(T + UP * (0.8 + (H - 0.8) * S.ease.out(a)), d)
		end)
		for i = 1, 3 do
			G.after(i * 0.18, function()
				if all[1].Parent then
					S.show("label", T + UP * (i * 3) + side * 2.5, { tx = WORDS[i], c = (i == 3) and cR or GOLD, size = 0.7 + i * 0.1 })
				end
			end, "martellone scala")
		end
		G.after(0.6, function()
			if not (u.alive and bell.Parent) then
				return
			end
			S.show("label", top + UP * 3, { tx = "DIIIN!", c = GOLD, size = 1.3 })
			S.show("ring", top, { c = GOLD, r = 4, dur = 0.4 })
			S.say(bell, "OPS!", cR, 0.6)
			S.warn(P, 4, 0.8, Color3.fromRGB(255, 80, 80))
			S.fly(bell, top, P + UP * 1.2, 0.8, 8, function()
				if not u.alive then
					return
				end
				S.show("label", P + UP * 6, { tx = "DOOONG!", c = GOLD, size = 1.4 })
				S.show("ring", P + UP * 1, { c = c, r = 6, dur = 0.5 })
				S.fx("thud", { pos = P, r = 4 })
				S.shake(P, 1)
				S.hit(u, P, 4, 10 * k, { knock = 14, stun = 0.9, fx = item.fx, bag = w })
				S.anim(0.3, function(a)
					puck.CFrame = S.face(T + UP * (H - (H - 0.8) * a), d)
				end)
			end, 1)
		end, "martellone campana")
		G.after(2.1, function()
			for i = 1, #all do
				if all[i].Parent then
					S.fade(all[i], 0.5)
				end
			end
			if bell.Parent then
				S.fade(bell, 0.5)
			end
		end, "martellone via")
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 3 ~= 1 then
				return
			end
			tower(ps, item, w)
		end,
	}
end
