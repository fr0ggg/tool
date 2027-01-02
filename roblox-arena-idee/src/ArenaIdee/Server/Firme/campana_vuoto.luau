-- CAMPANA A VUOTO (stella O, force): il risucchio verso la campana resta. Al primo uso e poi ogni tre, accanto
-- al nemico cala una campana di vetro con dentro un campanellino e un marshmallow piccolo piccolo. La
-- pompa fa "PFF! PFF! PFF!" e tira via l'aria: il campanellino suona "DIN DON!"... "din don"... "..." (senza
-- aria il suono sparisce!) e il marshmallow si gonfia, si gonfia, finche' "POP!" solleva la campana come un
-- cappello. Gigante e morbidissimo rimbalza sul nemico (il cerchio e' l'avviso): "PLOF!". Poi "FSSS..."
-- l'aria torna e il marshmallow si sgonfia tranquillo.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local GLASS = Color3.fromRGB(200, 235, 250)
	local STEEL = Color3.fromRGB(170, 175, 185)
	local MALLOW = Color3.fromRGB(255, 245, 240)
	local GOLD = Color3.fromRGB(255, 205, 70)

	local function vacuum(ps, item, w)
		local u = ps.unit
		local e = u and u.alive and S.enemy(u, 45)
		if not (e and u.root) then
			return
		end
		w.vuotoT = G.now() + 3
		local k = S.mul(item)
		local bag = { item = item }
		local cG = item.colors[1] or GLASS
		local cS = item.colors[2] or STEEL
		local c = G.fxColor(item.fx, Color3.fromRGB(255, 150, 200))
		local P = S.ground(G.pos(e))
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.1 then
			d = S.dir(u, ps.aim)
		end
		local side = Vector3.new(-d.Z, 0, d.X)
		local B = P - d * 4 + side * 2
		local L = 3
		local plate = S.part({ shape = "Cylinder", size = Vector3.new(0.3, 5.4, 5.4), color = cS, mat = "Metal", life = L, cf = CFrame.new(B + UP * 0.15) * CFrame.Angles(0, 0, math.pi / 2) })
		local jar = S.part({ shape = "Cylinder", size = Vector3.new(3.6, 4.4, 4.4), color = cG, mat = "Glass", transp = 0.6, life = L })
		local dome = S.part({ shape = "Ball", size = Vector3.new(4.4, 4.4, 4.4), color = cG, mat = "Glass", transp = 0.6, life = L })
		local pump = S.part({ shape = "Cylinder", size = Vector3.new(2.6, 0.9, 0.9), color = cS, mat = "Metal", life = L, cf = CFrame.new(B + side * 3.6 + UP * 1.3) * CFrame.Angles(0, 0, math.pi / 2) })
		local rod = S.part({ size = Vector3.new(0.25, 1.6, 0.25), color = cS, mat = "Metal", life = L })
		local bell = S.part({ shape = "Ball", size = Vector3.new(0.7, 0.7, 0.7), color = GOLD, mat = "Metal", life = L, pos = B + UP * 0.7 + side * 1.2 })
		local mallow = S.part({ shape = "Cylinder", size = Vector3.new(1, 1.2, 1.2), color = MALLOW, life = L })
		local st = { jy = 9, s = 1, mp = B + UP * 0.8, pump = 0 }
		S.loop(function(dt, t)
			if not mallow.Parent then
				return false
			end
			if jar.Parent then
				jar.CFrame = CFrame.new(B + UP * (st.jy + 1.9)) * CFrame.Angles(0, 0, math.pi / 2)
				dome.CFrame = CFrame.new(B + UP * (st.jy + 3.7))
			end
			rod.CFrame = CFrame.new(B + side * 3.6 + UP * (3 - st.pump))
			local wob = 1 + math.sin(t * 9) * 0.05 * st.s
			mallow.Size = Vector3.new(1 * st.s * wob, 1.2 * st.s, 1.2 * st.s)
			mallow.CFrame = CFrame.new(st.mp + UP * (0.5 * (st.s - 1))) * CFrame.Angles(0, 0, math.pi / 2)
			return u.alive
		end, L)
		S.anim(0.3, function(a)
			st.jy = 9 * (1 - a * a)
		end)
		local words = { { "DIN DON!", 1 }, { "din don", 0.6 }, { "...", 0.5 } }
		for i = 1, 3 do
			G.after(0.3 + (i - 1) * 0.33, function()
				S.say(pump, "PFF!", cS, 0.3)
				S.anim(0.3, function(a)
					st.pump = math.sin(a * math.pi) * 1.2
					st.s = 1 + ((i - 1) + a) * 0.8
				end)
				S.show("label", bell.Position + UP * 3, { tx = words[i][1], c = GOLD, size = words[i][2] })
			end, "vuoto pompa")
		end
		G.after(1.05, function()
			S.warn(P, 4.5, 0.85, c)
		end, "vuoto avviso")
		G.after(1.3, function()
			S.show("label", B + UP * 7, { tx = "POP!", c = cG, size = 1.1 })
			S.remove(bell)
			local j0 = st.jy
			S.anim(0.3, function(a)
				st.jy = j0 + a * 8
				st.s = 3.4 + a * 2.4
			end, function()
				S.fade(jar, 0.3)
				S.fade(dome, 0.3)
			end)
		end, "vuoto pop")
		G.after(1.7, function()
			local from = st.mp
			S.anim(0.25, function(a)
				st.mp = from:Lerp(P, a) + UP * math.sin(a * math.pi) * 5
			end, function()
				if not u.alive then
					return
				end
				S.show("label", P + UP * 8, { tx = "PLOF!", c = c, size = 1.4 })
				S.fx("thud", { pos = P, r = 4 })
				S.hit(u, P, 4.5, 9 * k, { knock = 22, up = 10, fx = item.fx, bag = bag })
			end)
		end, "vuoto rimbalzo")
		G.after(2.2, function()
			S.say(mallow, "FSSS...", MALLOW, 0.5)
			local s0 = st.s
			S.anim(0.6, function(a)
				st.s = s0 + (1 - s0) * a
			end, function()
				S.fade(mallow, 0.2)
				S.fade(plate, 0.2)
				S.fade(pump, 0.2)
				S.fade(rod, 0.2)
			end)
		end, "vuoto sgonfia")
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 3 ~= 1 or G.now() < (w.vuotoT or 0) then
				return
			end
			vacuum(ps, item, w)
		end,
	}
end
