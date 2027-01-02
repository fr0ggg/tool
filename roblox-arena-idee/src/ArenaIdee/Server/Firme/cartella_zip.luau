-- FILE ZIP (stella O, strike): il colpo che comprime e rimpicciolisce resta. In piu' sopra il nemico compaiono
-- sei cubetti gialli tutti uguali in fila: "A A A A A A". Il file zip odia le ripetizioni: "COMPRIMO!", i
-- cubetti scorrono uno dentro l'altro come un cannocchiale e diventano UN SOLO cubo marrone, piccolo e
-- pesantissimo, "6xA" (a terra il cerchio e' l'avviso). Il cubo trema... e gli cade in testa: "ZIPPATO!".
-- Poi rimbalza e si riapre di colpo: i sei cubetti schizzano fuori da tutte le parti, "ESTRAI TUTTO!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local YELLOW = Color3.fromRGB(250, 205, 60)
	local BROWN = Color3.fromRGB(120, 80, 45)
	local WHITE = Color3.fromRGB(250, 250, 250)

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			local u = S.owner(rec)
			local item = rec.item
			rec.life = 4.5
			rec.expires = G.now() + 4.5
			if not (u and u.alive and u.root) then
				return
			end
			S.base(u, item, { pos = spot }, rec.ps)
			local k = S.mul(item)
			local cY = item.colors[1] or YELLOW
			local cB = item.colors[2] or BROWN
			local c = G.fxColor(item.fx, cY)
			G.after(0.25, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local e = S.enemy(u, 60)
				local P = S.ground(e and G.pos(e) or (G.pos(u) + dir * 14))
				local d = G.flatDir(G.pos(u), P)
				if d.Magnitude < 0.1 then
					d = dir
				end
				local s = d:Cross(UP).Unit
				local L = 3.4
				local st = { squeeze = 0, y = 9, shake = 0, burst = 0 }
				local cubes = {}
				for i = 1, 6 do
					cubes[i] = S.part({ size = Vector3.new(1.4, 1.4, 1.4), color = cY, life = L })
				end
				local core = S.part({ size = Vector3.new(2.2, 2.2, 2.2), color = cB, mat = "Metal", transp = 1, life = L })
				local band = S.part({ size = Vector3.new(0.5, 2.3, 2.3), color = WHITE, transp = 1, life = L })
				local spray = {}
				for i = 1, 6 do
					local a = i * math.pi / 3
					spray[i] = (s * math.cos(a) + d * math.sin(a)) * 6
				end
				S.loop(function(dt, t)
					if not core.Parent then
						return false
					end
					local jig = s * math.sin(t * 70) * st.shake
					local mid = P + UP * st.y + jig
					for i = 1, 6 do
						local off = s * ((i - 3.5) * 1.8 * (1 - st.squeeze))
						local b = st.burst
						local p = mid + off + spray[i] * b + UP * (6 * b * (1 - b))
						cubes[i].CFrame = S.face(p, d) * CFrame.Angles(b * 5, b * 3, 0)
					end
					core.CFrame = S.face(mid, d)
					band.CFrame = core.CFrame
					return S.alive(rec)
				end, L)
				S.show("label", P + UP * 12, { tx = "A A A A A A", c = cY, size = 1 })
				S.seq({
					{ 0.45, function()
						if not S.alive(rec) then
							return
						end
						S.say(P + UP * 13, "COMPRIMO!", cB, 0.6)
						S.warn(P, 3.6, 1.15, c)
						S.anim(0.4, function(a)
							st.squeeze = S.ease.inOut(a)
						end, function()
							for i = 1, 6 do
								cubes[i].Transparency = 1
							end
							core.Transparency = 0
							band.Transparency = 0
							S.show("label", P + UP * 12, { tx = "6xA", c = cB, size = 1.2 })
							S.fx("pop", { c = cY, pos = P + UP * 9, r = 2 })
						end)
					end },
					{ 1.1, function()
						st.shake = 0.18
					end },
					{ 1.45, function()
						st.shake = 0
						S.anim(0.15, function(a)
							st.y = 9 - 7.9 * a * a
						end, function()
							if not (S.alive(rec) and u.alive) then
								return
							end
							S.fx("thud", { pos = P, r = 3.5 })
							S.shake(P, 0.5)
							S.show("label", P + UP * 7, { tx = "ZIPPATO!", c = c, size = 1.3 })
							local _, list = S.hit(u, P, 3.6, 11 * k, { knock = 6, stun = 0.6, fx = item.fx, bag = rec })
							for i = 1, #list do
								S.status(list[i].u, "shrink", 2)
							end
							S.warn(P, 5, 0.65, cY)
						end)
					end },
					{ 2.25, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						core.Transparency = 1
						band.Transparency = 1
						for i = 1, 6 do
							cubes[i].Transparency = 0
						end
						st.squeeze = 1
						S.show("label", P + UP * 8, { tx = "ESTRAI TUTTO!", c = cY, size = 1.2 })
						S.fx("pop", { c = cY, pos = P + UP * 1.5, r = 5 })
						S.hit(u, P, 5, 4 * k, { knock = 20, up = 8, fx = item.fx, bag = rec })
						S.anim(0.6, function(a)
							st.burst = a
						end)
					end },
					{ 2.9, function()
						for i = 1, 6 do
							S.fade(cubes[i], 0.3)
						end
						S.remove(core, 0.3)
						S.remove(band, 0.3)
					end },
				})
			end, "cartella_zip")
		end,
	}
end
