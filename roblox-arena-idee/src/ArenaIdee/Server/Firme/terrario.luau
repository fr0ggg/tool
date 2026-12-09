-- TERRARIO (stella S, build): la teca di vetro che chiude i nemici resta. In piu' attorno al nemico si alzano
-- quattro pareti di vetro: e' un terrario tutto suo, con il suo MICROCLIMA! In alto si forma una nuvoletta che
-- gli fa piovere addosso, "PIC PIC PIC", e il vetro si appanna. In un angolo spunta una FELCE ancora arrotolata
-- come un ricciolo, "SSST... STA DORMENDO" (il cerchio e' l'avviso). Poi si sveglia e si srotola di scatto
-- tutta in una volta: "SROTOLA!", e il nemico vola fuori. Le pareti tornano giu' nel terreno.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local GLASS = Color3.fromRGB(200, 230, 240)
	local FERN = Color3.fromRGB(60, 160, 70)
	local CLOUD = Color3.fromRGB(245, 248, 255)
	local DROP = Color3.fromRGB(110, 170, 255)
	local NS = 9
	local SEG = 0.75

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			rec.life = 4
			rec.expires = G.now() + 4
			local u = S.owner(rec)
			if not (u and u.alive) then
				return
			end
			local item = rec.item
			pcall(S.base, u, item, { pos = spot }, rec.ps)
			G.after(0.2, function()
				if not (S.alive(rec) and u.alive and u.root) then
					return
				end
				local k = S.mul(item)
				local cG = item.colors[1] or GLASS
				local cF = item.colors[2] or FERN
				local c = G.fxColor(item.fx, cF)
				local e = S.enemy(u, 55)
				local P = S.ground(e and G.pos(e) or spot)
				local d = G.flatDir(G.pos(u), P)
				local side = Vector3.new(-d.Z, 0, d.X)
				local L = 3.6
				local walls = {}
				local wdir = { d, -d, side, -side }
				for i = 1, 4 do
					walls[i] = S.part({ size = Vector3.new(6.4, 5, 0.25), color = cG, mat = "Glass", transp = 0.6, life = L })
				end
				local puffs = {}
				for i = 1, 3 do
					puffs[i] = S.part({ shape = "Ball", size = Vector3.new(1.6 + i * 0.3, 1.6 + i * 0.3, 1.6 + i * 0.3), color = CLOUD, transp = 1, life = L })
				end
				local drops = {}
				for i = 1, 5 do
					drops[i] = S.part({ size = Vector3.new(0.12, 0.5, 0.12), color = DROP, neon = true, transp = 1, life = L })
				end
				local segs = {}
				for i = 1, NS do
					local th = 0.5 - i * 0.035
					segs[i] = S.part({ shape = "Cylinder", size = Vector3.new(SEG + 0.1, th, th), color = cF, transp = 1, life = L })
				end
				local leaves = {}
				for i = 1, 3 do
					leaves[i] = S.part({ size = Vector3.new(1.2, 0.08, 0.5), color = cF, transp = 1, life = L })
				end
				local root = P - d * 2.1 - side * 2.1
				local f = G.flatDir(root, P)
				-- h = altezza pareti, cloud = nuvola, rain, fog = vetro appannato, fern = felce visibile, curl = 1 arrotolata
				local st = { h = 0, cloud = 0, rain = false, fog = 0, fern = false, curl = 1 }
				S.loop(function(dt, t)
					if not walls[1].Parent then
						return false
					end
					for i = 1, 4 do
						local n = wdir[i]
						local c0 = P + n * 3.2 + UP * (2.5 - 5 * (1 - st.h))
						walls[i].CFrame = CFrame.lookAt(c0, c0 + n)
						walls[i].Transparency = 0.6 - 0.25 * st.fog
					end
					for i = 1, 3 do
						local o = Vector3.new(math.cos(i * 2.1 + t), 0, math.sin(i * 2.1 + t)) * 0.8
						puffs[i].CFrame = CFrame.new(P + UP * 5.6 + o)
						puffs[i].Transparency = 1 - 0.9 * st.cloud
					end
					for i = 1, 5 do
						local ph = (t * 1.8 + i / 5) % 1
						local o = Vector3.new(math.cos(i * 1.3), 0, math.sin(i * 1.3)) * (0.4 + i * 0.3)
						drops[i].CFrame = CFrame.new(P + o + UP * (5 - ph * 5))
						drops[i].Transparency = st.rain and 0.1 or 1
					end
					-- la felce: catena di pezzi, ogni pezzo gira un po' di piu' del precedente (ricciolo)
					local p = root
					local th = 0
					for i = 1, NS do
						th = th + st.curl * (0.22 + 0.11 * i) + (1 - st.curl) * 0.13
						local v = UP * math.cos(th) + f * math.sin(th)
						local q = p + v * SEG
						segs[i].CFrame = CFrame.lookAt((p + q) / 2, q) * CFrame.Angles(0, math.pi / 2, 0)
						segs[i].Transparency = st.fern and 0 or 1
						if i == 3 or i == 5 or i == 7 then
							local li = (i - 1) / 2
							local sl = Vector3.new(-f.Z, 0, f.X)
							leaves[li].CFrame = CFrame.lookAt(q, q + sl) * CFrame.new(0, 0, -0.5)
							leaves[li].Transparency = (st.fern and st.curl < 0.4) and 0 or 1
						end
						p = q
					end
					return S.alive(rec)
				end, L)
				S.warn(P, 3, 0.8, c)
				S.anim(0.3, function(a)
					st.h = S.ease.out(a)
				end)
				S.say(P + UP * 7, "MICROCLIMA!", cG, 0.6)
				S.seq({
					{ 0.3, function()
						S.anim(0.3, function(a)
							st.cloud = a
						end)
					end },
					{ 0.8, function()
						st.rain = true
						if u.alive then
							S.show("label", P + UP * 7, { tx = "PIC PIC PIC", c = DROP, size = 0.8 })
							S.hit(u, P, 3, 3 * k, { knock = 0, slow = 1.4, fx = item.fx, bag = rec })
						end
						S.anim(0.6, function(a)
							st.fog = a
						end)
					end },
					{ 1.3, function()
						st.fern = true
						S.say(root + UP * 3, "SSST... STA DORMENDO", cF, 0.7)
						S.warn(P, 3, 0.8, c)
					end },
					{ 1.6, function()
						st.rain = false
					end },
					{ 2.1, function()
						S.anim(0.18, function(a)
							st.curl = 1 - S.ease.out(a)
						end)
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.show("label", P + UP * 7, { tx = "SROTOLA!", c = cF, size = 1.3 })
						S.hit(u, P, 3.2, 8 * k, { knock = 10, up = 24, fx = item.fx, bag = rec })
					end },
					{ 2.6, function()
						S.anim(0.4, function(a)
							st.h = 1 - a
							st.cloud = 1 - a
						end)
						S.show("smoke", P + UP * 5.5, { c = CLOUD, n = 4 })
					end },
					{ 3.1, function()
						for i = 1, NS do
							S.fade(segs[i], 0.35)
						end
						for i = 1, 3 do
							S.fade(leaves[i], 0.35)
						end
					end },
				})
			end, "terrario")
		end,
	}
end
