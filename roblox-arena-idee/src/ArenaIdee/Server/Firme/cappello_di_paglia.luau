-- CAPPELLO DI PAGLIA (stella P, throw): lo lanci come un frisbee e ti torna in testa, come sempre. In piu'
-- "CHE CALDO!": accanto al nemico compare un cappello di paglia gigante tenuto da una mano invisibile, che
-- si mette a fare VENTO come un ventaglio. Prima uno sventolio, "FLAP!", poi un altro piu' forte, "FLAP!",
-- e al terzo "FLAAAP!" la folata (il cerchio e' l'avviso) lo porta via tra le foglie. Poi il cappello vola
-- da te: "AAAH, CHE FRESCO!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local STRAW = Color3.fromRGB(235, 205, 130)
	local RIBBON = Color3.fromRGB(220, 50, 50)
	local LEAFC = Color3.fromRGB(110, 170, 70)

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			rec.life = 3.8
			rec.expires = G.now() + 3.8
			local u = S.owner(rec)
			if not (u and u.alive and u.root) then
				return
			end
			local item = rec.item
			pcall(S.base, u, item, { pos = spot }, rec.ps)
			local k = S.mul(item)
			local cS = item.colors[1] or STRAW
			local cR = item.colors[2] or RIBBON
			local c = G.fxColor(item.fx, cR)
			G.after(0.2, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local e = S.enemy(u, 55)
				local P = S.ground(e and G.pos(e) or spot)
				local d = G.flatDir(G.pos(u), P)
				if d.Magnitude < 0.1 then
					d = dir
				end
				local side = Vector3.new(-d.Z, 0, d.X)
				local H = P - side * 5
				local L = 3.4
				local brim = S.part({ shape = "Cylinder", size = Vector3.new(0.3, 7, 7), color = cS, mat = "Fabric", life = L })
				local crown = S.part({ shape = "Cylinder", size = Vector3.new(2, 3.4, 3.4), color = cS, mat = "Fabric", life = L })
				local band = S.part({ shape = "Cylinder", size = Vector3.new(0.55, 3.5, 3.5), color = cR, life = L })
				-- swing: angolo dello sventolio; pos: centro del cappello (nil = accanto al nemico)
				local st = { swing = 0, y = 12, pos = nil }
				S.loop(function()
					if not brim.Parent then
						return false
					end
					local p = st.pos or (H + UP * (4 + st.y))
					-- il cappello sta in piedi, la tesa guarda il nemico e ruota attorno all'asse verticale
					local cf = CFrame.lookAt(p, p + side) * CFrame.Angles(0, st.swing, 0)
					brim.CFrame = cf * CFrame.Angles(0, math.pi / 2, 0)
					crown.CFrame = cf * CFrame.new(0, 0, 1) * CFrame.Angles(0, math.pi / 2, 0)
					band.CFrame = cf * CFrame.new(0, 0, 0.5) * CFrame.Angles(0, math.pi / 2, 0)
					return S.alive(rec)
				end, L)
				S.anim(0.3, function(a)
					st.y = 12 * (1 - S.ease.out(a))
				end)
				S.say(H + UP * 9, "CHE CALDO!", cR, 0.7)
				-- tre sventolate sempre piu' forti: { tempo, danno, spinta, scritta }
				local gusts = { { 0.9, 2, 8, "FLAP!" }, { 1.5, 3, 12, "FLAP!" }, { 2.3, 7, 45, "FLAAAP!" } }
				S.warn(P, 3.5, 0.6, c)
				for i = 1, #gusts do
					local g = gusts[i]
					S.seq({
						{ g[1] - 0.35, function()
							local big = (i == 3) and 1.6 or 1
							S.anim(0.35, function(a)
								st.swing = -0.9 * big * math.sin(a * math.pi * 0.5)
							end)
						end },
						{ g[1], function()
							if not (S.alive(rec) and u.alive) then
								return
							end
							S.anim(0.2, function(a)
								st.swing = st.swing * (1 - a) + 0.6 * a
							end)
							S.fx("cone", { c = Color3.fromRGB(230, 245, 255), dir = side, from = H + UP * 3, range = 12 })
							S.say(P + UP * (4 + i), g[4], cS, 0.4)
							S.show("props", P + UP * 2, { mode = "wedge", c = LEAFC, n = 3 + i * 2, size = 0.4 })
							S.cone(u, H + UP * 2 - side * 1, side, 13, 45, g[2] * k, { knock = g[3], up = (i == 3) and 10 or 0, fx = item.fx, bag = rec })
							if i < 3 then
								S.warn(P, 3.5, gusts[i + 1][1] - g[1], c)
							end
						end },
					})
				end
				S.seq({
					{ 2.7, function()
						if not u.alive then
							return
						end
						local p0 = H + UP * 4
						S.anim(0.5, function(a)
							st.pos = p0:Lerp(G.pos(u) + UP * 4, a) + UP * 3 * math.sin(a * math.pi)
							st.swing = a * 6
						end, function()
							S.say(u.model, "AAAH, CHE FRESCO!", cS, 0.6)
							S.fade(brim, 0.2)
							S.fade(crown, 0.2)
							S.fade(band, 0.2)
						end)
					end },
				})
			end, "cappello_di_paglia")
		end,
	}
end
