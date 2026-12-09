-- ABBASSATI (stella K, buff): ti fai minuscolo di colpo e i colpi ti passano sopra, come sempre. In piu'
-- accanto a te si pianta un PUNTO ESCLAMATIVO gigante che grida "GIU' LA TESTA!" (il grande cerchio a
-- terra e' l'avviso). Si sdraia in orizzontale all'altezza del petto e gira attorno a te come una sbarra
-- girevole, due giri sempre piu' veloci: tu sei piccolo e ti passa sopra, chi e' in piedi invece si prende
-- la stangata, "SWOOSH!" e "SWOOOSH!". Poi si rimette dritto, il puntino torna al suo posto: "!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local YELLOW = Color3.fromRGB(255, 215, 40)
	local BLACK = Color3.fromRGB(30, 30, 30)

	local function sweep(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local c = G.fxColor(item.fx, item.colors[1] or YELLOW)
		local c2 = item.colors[2] or BLACK
		local B = S.ground(G.pos(u))
		local e = S.enemy(u, 45)
		local d = e and G.flatDir(B, G.pos(e)) or S.dir(u, ps.aim)
		if d.Magnitude < 0.1 then
			d = Vector3.new(0, 0, -1)
		end
		local R = 16
		local Y = 2.4
		local L = 3.4
		local bar = S.part({ size = Vector3.new(1.6, R, 1.6), color = c, neon = true, life = L })
		local band = S.part({ size = Vector3.new(1.7, 0.5, 1.7), color = c2, life = L })
		local dot = S.part({ shape = "Ball", size = Vector3.new(1.8, 1.8, 1.8), color = c, neon = true, life = L })
		-- tilt: 0 in piedi, 1 sdraiato; yaw = angolo di rotazione attorno a te
		local st = { tilt = 0, yaw = math.atan2(-d.X, -d.Z), grow = 0 }
		local function tipDir()
			return Vector3.new(-math.sin(st.yaw), 0, -math.cos(st.yaw))
		end
		local pivot = B + UP * Y
		S.loop(function()
			if not bar.Parent then
				return false
			end
			local fwd = tipDir()
			local rot = CFrame.new(pivot) * CFrame.Angles(0, st.yaw, 0) * CFrame.Angles(-st.tilt * math.pi / 2, 0, 0)
			local h = R * st.grow
			bar.Size = Vector3.new(1.6, math.max(0.1, h), 1.6)
			bar.CFrame = rot * CFrame.new(0, h / 2, 0)
			band.CFrame = rot * CFrame.new(0, h * 0.75, 0)
			dot.CFrame = CFrame.new(B + UP * 0.9 + fwd * 1.5 * (1 - st.tilt))
			return true
		end, L)
		S.anim(0.3, function(a)
			st.grow = S.ease.back(a)
		end)
		S.say(B + UP * (R + 3), "GIU' LA TESTA!", c, 0.9)
		S.warn(B, R, 1.05, c)
		S.seq({
			{ 0.45, function()
				S.anim(0.4, function(a)
					st.tilt = S.ease.out(a)
				end)
			end },
			{ 1.05, function()
				if not u.alive then
					return
				end
				local y0 = st.yaw
				local seen1, seen2 = {}, {}
				local said = false
				S.anim(1.0, function(a)
					-- due giri, il secondo piu' veloce
					st.yaw = y0 + math.pi * 4 * a * a
					if not u.alive then
						return
					end
					local tip = pivot + tipDir() * R
					if a < 0.7 then
						S.sweep(u, pivot, tip, 1.8, 6 * k, { knock = 14, fx = item.fx, bag = bag }, seen1)
					else
						if not said then
							said = true
							S.show("label", B + UP * 7, { tx = "SWOOOSH!", c = c, size = 1.3 })
						end
						S.sweep(u, pivot, tip, 1.8, 6 * k, { knock = 22, up = 12, stun = 0.4, fx = item.fx, bag = bag }, seen2)
					end
				end)
				S.show("label", B + UP * 6, { tx = "SWOOSH!", c = c, size = 1 })
				S.show("ring", B + UP * Y, { c = c, r = R, dur = 0.8 })
			end },
			{ 2.15, function()
				S.anim(0.35, function(a)
					st.tilt = 1 - S.ease.out(a)
				end, function()
					S.show("label", B + UP * (R + 2), { tx = "!", c = c, size = 1.5 })
				end)
			end },
			{ 2.8, function()
				S.fade(bar, 0.4)
				S.fade(band, 0.4)
				S.fade(dot, 0.4)
			end },
		})
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			sweep(ps, item)
		end,
	}
end
