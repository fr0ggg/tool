-- LATTINA SCHIACCIATA (stella N, throw): il calcio alla lattina che rotola tra le gambe resta. In piu'
-- arriva una LATTINA GIGANTE tutta accartocciata che striscia verso il nemico come una fisarmonica,
-- "CRIC... CROC...", schiacciandosi e allungandosi. Arrivata davanti a lui si stufa di prendere calci:
-- le spunta una gamba, "ORA TOCCA A ME!", carica all'indietro (il cerchio avvisa) e "CALCIONE!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local TIN = Color3.fromRGB(200, 205, 215)
	local SIDE = CFrame.Angles(0, math.pi / 2, 0)

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			rec.life = 3.8
			rec.expires = G.now() + 3.8
			local u = S.owner(rec)
			if not (u and u.alive) then
				return
			end
			local item = rec.item
			pcall(S.base, u, item, { pos = spot }, rec.ps)
			local k = S.mul(item)
			local cR = item.colors[1] or Color3.fromRGB(220, 40, 45)
			local cS = item.colors[2] or TIN
			local c = G.fxColor(item.fx, cR)
			G.after(0.2, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local e = S.enemy(u, 55)
				local O = S.ground(G.pos(u))
				local P = S.ground(e and G.pos(e) or (O + dir * 16))
				local d = G.flatDir(O, P)
				if d.Magnitude < 0.1 then
					d = dir
				end
				local A = O + d * 3
				local B = P - d * 3.2
				local L = 3.4
				-- tre fasce accartocciate + due bordi + la gamba con la scarpa
				local bands = {}
				for i = 1, 3 do
					bands[i] = S.part({ shape = "Cylinder", size = Vector3.new(1, 3, 3), color = (i == 2) and cS or cR, mat = "Metal", life = L })
				end
				local rimA = S.part({ shape = "Cylinder", size = Vector3.new(0.25, 3.1, 3.1), color = cS, mat = "Metal", life = L })
				local rimB = S.part({ shape = "Cylinder", size = Vector3.new(0.25, 3.1, 3.1), color = cS, mat = "Metal", life = L })
				local leg = S.part({ size = Vector3.new(0.5, 3, 0.5), color = cS, mat = "Metal", transp = 1, life = L })
				local shoe = S.part({ size = Vector3.new(1, 0.7, 1.7), color = Color3.fromRGB(250, 250, 250), transp = 1, life = L })
				-- st.f = avanzamento (0..1), st.len = lunghezza della fisarmonica, st.y = altezza, st.leg = angolo della gamba
				local st = { f = 0, len = 1.6, y = 1.5, leg = 0, legOn = false }
				S.loop(function()
					if not bands[1].Parent then
						return false
					end
					local F = S.face(A:Lerp(B, st.f) + UP * st.y, d)
					local w = st.len / 3
					for i = 1, 3 do
						bands[i].Size = Vector3.new(w * 0.95, 3 - math.abs(i - 2) * 0.35, 3 - math.abs(i - 2) * 0.35)
						bands[i].CFrame = F * CFrame.new(0, 0, (i - 2) * w) * SIDE * CFrame.Angles(i * 0.3, 0, 0)
					end
					rimA.CFrame = F * CFrame.new(0, 0, st.len / 2) * SIDE
					rimB.CFrame = F * CFrame.new(0, 0, -st.len / 2) * SIDE
					if st.legOn then
						local hip = F * CFrame.new(0, -0.6, 0) * CFrame.Angles(st.leg, 0, 0)
						leg.CFrame = hip * CFrame.new(0, -1.5, 0)
						shoe.CFrame = hip * CFrame.new(0, -3, -0.4)
					end
					return S.alive(rec)
				end, L)
				-- la camminata a fisarmonica: si schiaccia, si allunga, avanza a scatti
				S.say(A + UP * 4, "CRIC... CROC...", cS, 0.9)
				S.anim(1.1, function(a)
					local s = math.sin(a * math.pi * 3)
					st.len = 1.6 + 2.4 * s * s
					st.f = a - math.sin(a * math.pi * 6) / (math.pi * 6)
				end)
				S.seq({
					{ 1.1, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						st.legOn = true
						leg.Transparency = 0
						shoe.Transparency = 0
						S.say(bands[2], "ORA TOCCA A ME!", cR, 0.8)
						S.warn(P, 4, 0.7, c)
						S.anim(0.6, function(a)
							st.y = 1.5 + 2 * S.ease.out(a)
							st.leg = -1.3 * S.ease.out(a)
							st.len = 1.6 + math.sin(a * 30) * 0.15
						end)
					end },
					{ 1.8, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.anim(0.12, function(a)
							st.leg = -1.3 + 2.9 * a
						end)
						S.show("label", P + UP * 7, { tx = "CALCIONE!", c = cR, size = 1.4 })
						S.show("glyphs", P + UP * 2, { tx = "*", c = cS, n = 6, mode = "burst" })
						S.fx("thud", { pos = P, r = 3 })
						S.hit(u, P, 4, 10 * k, { knock = 34, up = 14, stun = 0.4, fx = item.fx, bag = rec })
					end },
					{ 2.3, function()
						S.say(bands[2], "...E UNO A ZERO!", cS, 0.7)
						S.anim(0.6, function(a)
							st.leg = 1.6 * (1 - a)
							st.y = 3.5 - 2 * a
						end)
					end },
					{ 3, function()
						for i = 1, 3 do
							S.fade(bands[i], 0.3)
						end
						S.fade(rimA, 0.3)
						S.fade(rimB, 0.3)
						S.fade(leg, 0.3)
						S.fade(shoe, 0.3)
					end },
				})
			end, "lattina calcione")
		end,
	}
end
