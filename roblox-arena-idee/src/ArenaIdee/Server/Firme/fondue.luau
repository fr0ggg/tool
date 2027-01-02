-- FONDUE (stella K, trap): la pentola di formaggio fuso che incolla e scotta resta. In piu' sotto il nemico
-- si allarga una pozza di fonduta che borbotta (il cerchio giallo) e dal cielo scende un FORCHETTONE da
-- fonduta lunghissimo: si pianta nella pozza e gira gira, "GIRA... GIRA...", avvolgendo il nemico nei fili
-- di formaggio. Poi "SU!": il forchettone si alza di scatto, i fili si tendono come elastici e "SBOING!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local STEEL = Color3.fromRGB(200, 205, 215)
	local WOOD = Color3.fromRGB(150, 95, 55)
	local NS = 5

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			local u = S.owner(rec)
			local item = rec.item
			rec.life = 4.2
			rec.expires = G.now() + 4.2
			if not (u and u.alive and u.root) then
				return
			end
			S.base(u, item, { pos = spot }, rec.ps)
			local k = S.mul(item)
			local cY = item.colors[1] or Color3.fromRGB(250, 205, 80)
			local c = G.fxColor(item.fx, cY)
			G.after(0.25, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local e = S.enemy(u, 60)
				local P = S.ground(e and G.pos(e) or (spot + dir * 12))
				local L = 3.4
				local pool = S.part({ shape = "Cylinder", size = Vector3.new(0.3, 1, 1), color = cY, life = L })
				local handle = S.part({ shape = "Cylinder", size = Vector3.new(10, 0.45, 0.45), color = WOOD, mat = "Wood", life = L })
				local bar = S.part({ size = Vector3.new(1.6, 0.25, 0.25), color = STEEL, mat = "Metal", life = L })
				local prongs = {}
				for i = 1, 3 do
					prongs[i] = S.part({ size = Vector3.new(0.2, 1.8, 0.2), color = STEEL, mat = "Metal", life = L })
				end
				local strands = {}
				for i = 1, NS do
					strands[i] = S.part({ size = Vector3.new(0.2, 0.2, 1), color = cY, transp = 1, life = L })
				end
				-- h = altezza della punta, spin = rotazione, wind = fili avvolti (0..1), pull = fili tesi verso l'alto
				local st = { h = 20, spin = 0, spd = 0, wind = 0, pull = false, show = false, r = 0.5 }
				S.loop(function(dt, t)
					if not handle.Parent then
						return false
					end
					st.spin = st.spin + dt * st.spd
					pool.Size = Vector3.new(0.3, st.r * 2, st.r * 2)
					pool.CFrame = CFrame.new(P + UP * (0.15 + math.abs(math.sin(t * 6)) * 0.08)) * CFrame.Angles(0, 0, math.pi / 2)
					local T = P + UP * st.h
					local rot = CFrame.new(T) * CFrame.Angles(0, st.spin, 0)
					handle.CFrame = rot * CFrame.new(0, 6.6, 0) * CFrame.Angles(0, 0, math.pi / 2)
					bar.CFrame = rot * CFrame.new(0, 1.5, 0)
					for i = 1, 3 do
						prongs[i].CFrame = rot * CFrame.new((i - 2) * 0.65, 0.7, 0)
					end
					for i = 1, NS do
						local s = strands[i]
						if st.show then
							local a = i * math.pi * 2 / NS + st.spin * 0.6
							local A
							if st.pull then
								A = P + UP * 1.6 + Vector3.new(math.cos(a), 0, math.sin(a)) * 0.6
							else
								A = P + UP * (0.3 + st.wind * 1.8) + Vector3.new(math.cos(a), 0, math.sin(a)) * (4 - 3 * st.wind)
							end
							local B = T + UP * 0.3
							local len = math.max(0.2, (B - A).Magnitude)
							s.Transparency = 0
							s.Size = Vector3.new(0.2, 0.2, len)
							s.CFrame = CFrame.lookAt((A + B) / 2, B)
						end
					end
					return t < L - 0.05
				end, L)
				S.anim(0.3, function(a)
					st.r = 0.5 + 4 * S.ease.out(a)
				end)
				S.say(P + UP * 4, "BLOB... BLOB...", cY, 0.7)
				S.warn(P, 4.5, 1.2, c)
				S.anim(0.5, function(a)
					st.h = 20 - 19 * S.ease.out(a)
				end)
				S.seq({
					{ 0.55, function()
						S.fx("thud", { pos = P, r = 3 })
						S.say(handle, "GIRA... GIRA...", WOOD, 0.9)
						st.show = true
						st.spd = 9
						S.anim(0.65, function(a)
							st.wind = a
						end)
					end },
					{ 1.2, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.show("glyphs", P + UP * 3, { tx = "~", c = cY, n = 6, mode = "swirl", dur = 0.6 })
						local _, list = S.hit(u, P, 4.5, 3 * k, { knock = 0, fx = item.fx, bag = rec })
						for i = 1, #(list or {}) do
							S.status(list[i].u, "glue", 1)
						end
					end },
					{ 1.55, function()
						st.spd = 0
						st.pull = true
						S.warn(P, 4.5, 0.7, c)
						S.say(handle, "PRONTI...", WOOD, 0.5)
					end },
					{ 2.15, function()
						S.say(handle, "SU!", WOOD, 0.5)
						S.anim(0.22, function(a)
							st.h = 1 + 10 * S.ease.out(a)
						end)
					end },
					{ 2.35, function()
						st.show = false
						for i = 1, NS do
							S.fade(strands[i], 0.15)
						end
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.show("label", P + UP * 6, { tx = "SBOING!", c = cY, size = 1.3 })
						S.show("props", P + UP * 2, { c = cY, n = 8, mode = "ball", dur = 0.6 })
						S.hit(u, P, 4.5, 7 * k, { knock = 6, up = 24, fx = item.fx, bag = rec })
					end },
					{ 2.9, function()
						S.fade(pool, 0.4)
						S.fade(handle, 0.3)
						S.fade(bar, 0.3)
						for i = 1, 3 do
							S.fade(prongs[i], 0.3)
						end
					end },
				})
			end, "fondue")
		end,
	}
end
