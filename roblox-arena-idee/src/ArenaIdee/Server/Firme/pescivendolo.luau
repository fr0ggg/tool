-- PESCIVENDOLO (stella R, melee): gli schiaffi col pesce restano. Al primo colpo e poi ogni quarto, sotto il
-- nemico si allunga il BANCO DEL MERCATO: un letto di ghiaccio tritato scintillante con fettine di limone e
-- prezzemolo (la corsia e' l'avviso). Il pescivendolo grida il pescato del giorno con tutto il fiato che ha:
-- "FRESCO! FRESCHISSIMO!", e il grido lo fa partire scivolando lungo il banco. In fondo una cassetta di
-- ghiaccio si ribalta, "CHE PESCATA!", e una valanga di cubetti torna indietro di corsa e lo travolge.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local ICE = Color3.fromRGB(215, 240, 255)
	local LEMON = Color3.fromRGB(255, 230, 70)
	local PARSLEY = Color3.fromRGB(70, 160, 60)
	local CRATE = Color3.fromRGB(70, 130, 200)
	local LEN = 15

	local function bench(ps, item, w)
		local u = ps.unit
		local e = u and u.alive and u.root and S.enemy(u, 40)
		if not e then
			return
		end
		w.bancoT = G.now() + 3
		local k = S.mul(item)
		local bag = { item = item }
		local cI = item.colors[2] or ICE
		local c = G.fxColor(item.fx, cI)
		local P = S.ground(G.pos(e))
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.1 then
			d = Vector3.new(0, 0, -1)
		end
		local side = Vector3.new(-d.Z, 0, d.X)
		local S0 = P - d * 2
		local E = S0 + d * LEN
		local L = 2.9
		local bed = S.part({ size = Vector3.new(5, 0.5, 1), color = cI, mat = "Ice", life = L })
		local deco = {}
		for i = 1, 5 do
			local isL = i % 2 == 1
			deco[i] = S.part({ shape = isL and "Cylinder" or "Ball", size = isL and Vector3.new(0.2, 1.3, 1.3) or Vector3.new(0.8, 0.8, 0.8), color = isL and LEMON or PARSLEY, life = L, cf = CFrame.new(P - UP * 9) })
		end
		local crate = S.part({ size = Vector3.new(4.6, 2.2, 2.6), color = CRATE, life = L })
		local st = { len = 0, tip = 0 }
		S.loop(function(dt, t)
			if not bed.Parent then
				return false
			end
			local l = math.max(1, LEN * st.len)
			bed.Size = Vector3.new(5, 0.5, l)
			bed.CFrame = CFrame.lookAt(S0 + d * (l / 2) + UP * 0.25, S0 + d * LEN + UP * 0.25)
			for i = 1, #deco do
				local f = i / 6
				if f <= st.len then
					local p = S0 + d * (LEN * f) + side * (((i % 2) * 2 - 1) * 1.6) + UP * 0.6
					deco[i].CFrame = CFrame.new(p) * CFrame.Angles(0, 0, math.pi / 2)
				end
			end
			crate.CFrame = CFrame.lookAt(E + UP * 1.6, E + UP * 1.6 + d) * CFrame.new(0, -1.1, 1.3) * CFrame.Angles(st.tip * 1.9, 0, 0) * CFrame.new(0, 1.1, -1.3)
			return u.alive
		end, L)
		S.anim(0.4, function(a)
			st.len = S.ease.out(a)
		end)
		S.part({ size = Vector3.new(5.4, 0.1, LEN), cf = CFrame.lookAt(S0 + d * (LEN / 2) + UP * 0.55, E + UP * 0.55), color = c, neon = true, transp = 0.55, life = 0.7 })
		S.warn(P, 3.5, 0.65, c)
		S.say(u.model, "PESCE FRESCO...", cI, 0.65)
		S.seq({
			{ 0.65, function()
				if not u.alive then
					return
				end
				S.show("label", P + UP * 6, { tx = "FRESCO! FRESCHISSIMO!", c = LEMON, size = 1.2 })
				S.show("ring", P + UP * 1, { c = cI, r = 4, n = 3 })
				S.hit(u, P - d * 2, 4.2, 4 * k, { knock = 26, slow = 1.2, fx = item.fx, bag = bag })
				S.show("sparkle", P + d * 4 + UP, { c = cI, n = 8 })
			end },
			{ 1.15, function()
				S.say(E + UP * 4, "CHE PESCATA!", CRATE, 0.7)
				S.anim(0.3, function(a)
					st.tip = S.ease.back(a)
				end)
				S.part({ size = Vector3.new(5.4, 0.1, LEN), cf = CFrame.lookAt(S0 + d * (LEN / 2) + UP * 0.6, E + UP * 0.6), color = c, neon = true, transp = 0.45, life = 0.6 })
				S.warn(S0 + d * (LEN * 0.6), 3, 0.6, c)
			end },
			{ 1.75, function()
				if not u.alive then
					return
				end
				local cubes = {}
				for i = 1, 6 do
					cubes[i] = S.part({ size = Vector3.new(1.2, 1.2, 1.2), color = cI, mat = "Ice", transp = 0.15, life = 1 })
				end
				local seen = {}
				local last = E
				S.anim(0.5, function(a)
					local front = E:Lerp(S0, a)
					for i = 1, 6 do
						local p = front + d * (i * 0.7) + side * (((i % 3) - 1) * 1.4) + UP * (0.9 + (i % 2) * 0.8)
						cubes[i].CFrame = CFrame.new(p) * CFrame.Angles(a * 9 + i, a * 7, 0)
					end
					if u.alive then
						local hits = S.sweep(u, last + UP, front + UP, 2.8, 7 * k, { knock = 14, up = 8, fx = item.fx, bag = bag }, seen)
						if #hits > 0 then
							S.show("label", G.pos(hits[1]) + UP * 5, { tx = "SCIAAAC!", c = cI, size = 1 })
						end
					end
					last = front
				end, function()
					for i = 1, 6 do
						S.fade(cubes[i], 0.25)
					end
				end)
			end },
			{ 2.4, function()
				S.fade(bed, 0.4)
				S.fade(crate, 0.4)
				for i = 1, #deco do
					S.fade(deco[i], 0.3)
				end
			end },
		})
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 4 ~= 1 or G.now() < (w.bancoT or 0) then
				return
			end
			bench(ps, item, w)
		end,
	}
end
