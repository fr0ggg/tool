-- ASCIUGAINSALATA (stella P, force): il vortice che fa girare i nemici come lattuga resta. Al primo uso e poi
-- ogni terzo, il nemico si ritrova DENTRO una centrifuga per insalata trasparente (il cerchio verde avvisa),
-- con le foglie di lattuga che gli girano attorno. Un ditone preme il pulsante sul coperchio: "PUMP! PUMP!
-- PUMP!", e a ogni pressione il cestello gira piu' forte. Poi il dito schiaccia il FRENO: "STOP!", tutto si
-- ferma di colpo e il nemico schizza fuori insieme alle goccioline: "ASCIUGATO!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local GREEN = Color3.fromRGB(120, 210, 90)
	local WHITE = Color3.fromRGB(245, 245, 245)
	local SKIN = Color3.fromRGB(255, 205, 160)
	local WATER = Color3.fromRGB(150, 210, 255)

	local function spin(ps, item, w)
		local u = ps.unit
		local e = u and u.alive and S.enemy(u, 45)
		if not e then
			return
		end
		w.spinT = G.now() + 3.4
		local k = S.mul(item)
		local bag = { item = item }
		local cG = item.colors[1] or GREEN
		local cW = item.colors[2] or WHITE
		local c = G.fxColor(item.fx, cG)
		local P = S.ground(G.pos(e))
		local R = 4.5
		local L = 3.4
		local bowl = S.part({ shape = "Cylinder", size = Vector3.new(5, R * 2, R * 2), color = cW, transp = 0.75, life = L })
		local lid = S.part({ shape = "Cylinder", size = Vector3.new(0.5, R * 2.1, R * 2.1), color = cW, transp = 0.3, life = L })
		local knob = S.part({ shape = "Cylinder", size = Vector3.new(1, 1.6, 1.6), color = cG, life = L })
		local finger = S.part({ size = Vector3.new(1.2, 3, 1.2), color = SKIN, life = L })
		local bars, leaves = {}, {}
		for i = 1, 6 do
			bars[i] = S.part({ size = Vector3.new(0.3, 4.6, 0.3), color = cW, life = L })
		end
		for i = 1, 4 do
			leaves[i] = S.part({ size = Vector3.new(1.8, 0.15, 1.3), color = cG, mat = "Grass", life = L })
		end
		local st = { y = -6, ang = 0, rpm = 1, press = 0, on = true }
		S.loop(function(dt, t)
			if not (st.on and bowl.Parent) then
				return false
			end
			st.ang = st.ang + dt * st.rpm
			local base = P + UP * st.y
			bowl.CFrame = CFrame.new(base + UP * 2.5) * CFrame.Angles(0, 0, math.pi / 2)
			lid.CFrame = CFrame.new(base + UP * 5.2) * CFrame.Angles(0, st.ang, math.pi / 2)
			knob.CFrame = CFrame.new(base + UP * (5.9 - st.press * 0.5)) * CFrame.Angles(0, 0, math.pi / 2)
			finger.CFrame = CFrame.new(base + UP * (8.4 + (1 - st.press) * 2.5)) * CFrame.Angles(0, 0, 0.15)
			for i = 1, 6 do
				local a = st.ang + i * math.pi / 3
				bars[i].CFrame = CFrame.new(base + UP * 2.5 + Vector3.new(math.cos(a), 0, math.sin(a)) * (R - 0.4))
			end
			for i = 1, 4 do
				local a = st.ang * 1.2 + i * math.pi / 2
				local q = base + UP * (1.5 + i * 0.7) + Vector3.new(math.cos(a), 0, math.sin(a)) * (R - 1.4)
				leaves[i].CFrame = CFrame.lookAt(q, q + Vector3.new(-math.sin(a), 0, math.cos(a))) * CFrame.Angles(0.5, 0, 0.6)
			end
			return u.alive
		end, L)
		S.anim(0.3, function(a)
			st.y = -6 * (1 - S.ease.back(a))
		end)
		S.warn(P, R, 0.75, c)
		local function pump(at, n)
			G.after(at, function()
				if not u.alive then
					return
				end
				S.anim(0.18, function(a)
					st.press = math.sin(a * math.pi)
				end)
				st.rpm = 3 + n * 6
				S.show("label", P + UP * (8 + n), { tx = "PUMP!", c = cG, size = 0.7 + n * 0.2 })
				S.hit(u, P, R, 2 * k, { knock = 0, fx = item.fx, bag = bag })
				for _, x in ipairs(S.targets(u.team, P, R)) do
					S.status(x.u, "confuse", 0.6, 1, u)
				end
			end, "asciugainsalata pompa")
		end
		pump(0.75, 1)
		pump(1.1, 2)
		pump(1.45, 3)
		G.after(1.5, function()
			S.warn(P, R + 1, 0.8, c)
			S.say(P + UP * 11, "FRENO...", cW, 0.6)
		end, "asciugainsalata avviso")
		S.seq({
			{ 2.3, function()
				if not u.alive then
					return
				end
				st.rpm = 0
				S.anim(0.15, function(a)
					st.press = a
				end)
				S.show("label", P + UP * 9, { tx = "STOP!", c = Color3.fromRGB(255, 70, 60), size = 1.4 })
				S.show("props", P + UP * 3, { mode = "ball", c = WATER, n = 12, size = 0.4 })
				S.show("label", P + UP * 6, { tx = "ASCIUGATO!", c = WATER, size = 1 })
				S.hit(u, P, R + 1, 8 * k, { knock = 22, up = 10, fx = item.fx, bag = bag })
			end },
			{ 2.8, function()
				S.anim(0.4, function(a)
					st.y = -6 * a
				end)
			end },
			{ 3.25, function()
				st.on = false
			end },
		})
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 3 ~= 1 or G.now() < (w.spinT or 0) then
				return
			end
			spin(ps, item, w)
		end,
	}
end
