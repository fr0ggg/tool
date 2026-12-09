-- CIRCUITO ELETTRICO (stella M, trap): le trappole a scossa restano. In piu' attorno al nemico si stende
-- per terra il circuitino di scuola: una pila gigante, i fili, una lampadina e un interruttore aperto
-- ("CIRCUITO APERTO..."). "CLIC!": l'interruttore si chiude e una pallina di corrente corre lungo i fili
-- per due giri, pizzicando chi sta vicino ai fili. La lampadina si accende sempre di piu', "DING!"... e "POP!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local RED = Color3.fromRGB(220, 40, 40)
	local BLACK = Color3.fromRGB(35, 35, 40)
	local COPPER = Color3.fromRGB(200, 120, 60)
	local BULB = Color3.fromRGB(255, 240, 150)

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			local u = S.owner(rec)
			local item = rec.item
			rec.life = 3.9
			rec.expires = G.now() + 3.9
			if not (u and u.alive and u.root) then
				return
			end
			pcall(S.base, u, item, { pos = spot }, rec.ps)
			local k = S.mul(item)
			local cR = item.colors[1] or RED
			local cK = item.colors[2] or BLACK
			local c = G.fxColor(item.fx, BULB)
			local L = 3.6
			G.after(0.2, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local e = S.enemy(u, 55)
				local P = S.ground(e and G.pos(e) or (G.pos(u) + dir * 14))
				local fx = G.flatDir(G.pos(u), P)
				if fx.Magnitude < 0.1 then
					fx = dir
				end
				local fz = Vector3.new(-fx.Z, 0, fx.X)
				local HX, HZ = 2.5, 3.6
				local C = { P - fx * HX - fz * HZ, P + fx * HX - fz * HZ, P + fx * HX + fz * HZ, P - fx * HX + fz * HZ }
				for i = 1, 4 do
					local a, b = C[i] + UP * 0.3, C[i % 4 + 1] + UP * 0.3
					S.part({ size = Vector3.new(0.3, 0.3, (b - a).Magnitude), color = COPPER, mat = "Metal", life = L, cf = CFrame.lookAt((a + b) / 2, b) })
				end
				-- pila sul lato -fz, lampadina sul lato +fz, interruttore sul lato vicino
				local bat = S.part({ shape = "Cylinder", size = Vector3.new(3.4, 1.8, 1.8), color = cR, life = L, cf = S.face(P - fz * HZ + UP * 1, fx) * CFrame.Angles(0, math.pi / 2, 0) })
				S.part({ shape = "Cylinder", size = Vector3.new(1.2, 1.85, 1.85), color = cK, life = L, cf = bat.CFrame * CFrame.new(-1.1, 0, 0) })
				local socket = P + fz * HZ
				S.part({ shape = "Cylinder", size = Vector3.new(0.9, 1.2, 1.2), color = Color3.fromRGB(170, 170, 180), mat = "Metal", life = L, cf = CFrame.new(socket + UP * 0.6) * CFrame.Angles(0, 0, math.pi / 2) })
				local bulb = S.part({ shape = "Ball", size = Vector3.new(2, 2, 2), color = c, mat = "Glass", transp = 0.6, life = L, cf = CFrame.new(socket + UP * 1.9) })
				local sw = P - fx * HX
				local lever = S.part({ size = Vector3.new(0.3, 0.3, 2.4), color = cK, mat = "Metal", life = L })
				local function setLever(ang)
					if lever.Parent then
						lever.CFrame = S.face(sw - fz * 1.2 + UP * 0.5, fz) * CFrame.Angles(ang, 0, 0) * CFrame.new(0, 0, -1.2)
					end
				end
				setLever(0.8)
				S.say(bat, "CIRCUITO APERTO...", cR, 0.7)
				S.warn(P, 4.5, 1.6, c)
				local dot = S.part({ shape = "Ball", size = Vector3.new(1.1, 1.1, 1.1), color = c, neon = true, transp = 1, life = L })
				S.seq({
					{ 0.6, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.anim(0.12, function(a)
							setLever(0.8 * (1 - a))
						end)
						S.show("label", sw + UP * 4, { tx = "CLIC!", c = cK, size = 0.9 })
						dot.Transparency = 0
						local seen = {}
						local lap = 0
						local prev = C[1] + UP * 0.5
						-- due giri lungo il rettangolo: la pallina pizzica chi sta vicino ai fili
						S.anim(1.3, function(a)
							local f = a * 2
							local nl = math.floor(f)
							if nl > lap then
								lap = nl
								seen = {}
								bulb.Transparency = 0.3
							end
							local q = (f - nl) * 4
							local i = math.min(math.floor(q), 3)
							local pos = C[i + 1]:Lerp(C[(i + 1) % 4 + 1], q - i) + UP * 0.5
							dot.CFrame = CFrame.new(pos)
							S.sweep(u, prev, pos, 3, 3 * k, { knock = 2, fx = item.fx, bag = rec }, seen)
							prev = pos
						end, function()
							S.fade(dot, 0.2)
						end)
						S.show("label", P + UP * 5, { tx = "ZZT ZZT", c = c, size = 0.8 })
					end },
					{ 2.0, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						bulb.Material = Enum.Material.Neon
						bulb.Transparency = 0
						S.show("label", socket + UP * 5, { tx = "DING!", c = c, size = 1.1 })
						S.warn(P, 5.5, 0.7, c)
						S.anim(0.6, function(a)
							local r = 2 + a * 1.8
							if bulb.Parent then
								bulb.Size = Vector3.new(r, r, r)
								bulb.CFrame = CFrame.new(socket + UP * (1 + r / 2))
							end
						end)
					end },
					{ 2.7, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.show("label", socket + UP * 6, { tx = "POP!", c = cR, size = 1.5 })
						S.show("props", socket + UP * 2, { c = c, n = 10, mode = "ball" })
						S.flash(socket + UP * 2, c, 10)
						S.remove(bulb)
						S.hit(u, P, 5.5, 9 * k, { knock = 14, stun = 1.2, fx = item.fx, bag = rec })
						S.say(bat, "PILA SCARICA...", cK, 0.7)
					end },
				})
			end, "circuito")
		end,
	}
end
