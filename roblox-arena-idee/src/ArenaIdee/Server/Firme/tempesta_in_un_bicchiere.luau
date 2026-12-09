-- TEMPESTA IN UN BICCHIERE (stella M, lancio): lanci un bicchiere d'acqua che atterra in piedi davanti al nemico.
-- Dentro c'e' un temporale in miniatura: una nuvoletta grigia, le onde che sbattono contro il vetro e tanti
-- fulminini. Due fulminini saltano fuori e lo pizzicano ("ZZT!"). Poi la burrasca cresce, "TRABOCCA!": il
-- bicchiere si rovescia verso di lui e l'onda della tempesta lo travolge, "SPLASH!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local GLASS = Color3.fromRGB(200, 230, 255)
	local WATER = Color3.fromRGB(60, 140, 230)
	local STORM = Color3.fromRGB(90, 95, 110)
	local ZAP = Color3.fromRGB(255, 240, 90)
	local VERT = CFrame.Angles(0, 0, math.pi / 2)

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			local u = S.owner(rec)
			local item = rec.item
			rec.life = 3.6
			rec.expires = G.now() + 3.6
			if not (u and u.alive and u.root) then
				return
			end
			local k = S.mul(item)
			local cW = item.colors[2] or WATER
			local cZ = G.fxColor(item.fx, ZAP)
			G.after(0.15, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local e = S.enemy(u, 60)
				local E = S.ground(e and G.pos(e) or (G.pos(u) + dir * 14))
				local d = G.flatDir(G.pos(u), E)
				if d.Magnitude < 0.1 then
					d = dir
				end
				local side = Vector3.new(-d.Z, 0, d.X)
				local s = math.clamp(item.size or 1, 0.8, 1.6)
				local H, R = 4 * s, 1.6 * s
				local P = S.ground(E - d * 3.5)
				local L = 3.2
				local glass = S.part({ shape = "Cylinder", size = Vector3.new(H, 2 * R, 2 * R), color = item.colors[1] or GLASS, mat = "Glass", transp = 0.55, life = L })
				local water = S.part({ shape = "Cylinder", size = Vector3.new(H * 0.6, 2 * R - 0.3, 2 * R - 0.3), color = cW, transp = 0.2, life = L })
				local c1 = S.part({ shape = "Ball", size = Vector3.new(1.4, 0.9, 1.4) * s, color = STORM, life = L })
				local c2 = S.part({ shape = "Ball", size = Vector3.new(1, 0.8, 1) * s, color = STORM, life = L })
				local st = { base = G.pos(u) + UP * 3, tilt = 0, shake = 0.1, fly = true }
				local function draw(t)
					local pivot = st.base + d * R
					local rot = CFrame.fromAxisAngle(side, -st.tilt)
					local function at(off)
						return pivot + rot:VectorToWorldSpace(st.base + off - pivot)
					end
					local wob = st.shake * math.sin(t * 30)
					glass.CFrame = CFrame.new(at(UP * (H / 2))) * rot * CFrame.Angles(0, 0, wob * 0.2) * VERT
					water.CFrame = CFrame.new(at(UP * (H * 0.3))) * rot * CFrame.Angles(wob, 0, wob) * VERT
					if not st.free then
						c1.CFrame = CFrame.new(at(UP * (H * 0.8) + side * 0.3 * math.sin(t * 7)))
						c2.CFrame = CFrame.new(at(UP * (H * 0.75) - side * 0.4 + d * 0.3 * math.cos(t * 6)))
					end
				end
				S.loop(function(dt, t)
					if not glass.Parent then
						return false
					end
					draw(t)
					return true
				end, L)
				local from = st.base
				S.anim(0.5, function(a)
					st.base = from:Lerp(P, a) + UP * (6 * 4 * a * (1 - a))
				end, function()
					S.show("label", P + UP * (H + 2), { tx = "TOC!", c = GLASS, size = 0.7 })
					S.say(P + UP * (H + 3), "BURRASCA IN ARRIVO!", cW, 0.9)
				end)
				-- fulminini dentro il vetro
				S.loop(function(dt, t)
					if not glass.Parent or st.tilt > 0 then
						return false
					end
					if t > 0.55 and math.random() < dt * 6 then
						local top = st.base + UP * (H * 0.75)
						S.fx("line", { c = cZ, from = top, to = st.base + UP * (H * 0.5) + side * (math.random() - 0.5) * R, w = 0.15 })
					end
					return true
				end, 2)
				G.after(0.55, function()
					if S.alive(rec) and u.alive then
						S.warn(S.ground(e and e.alive and G.pos(e) or E), 3.5, 0.9, cZ)
					end
				end, "bicchiere avviso")
				local function zap(at)
					G.after(at, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						local T = S.ground(e and e.alive and G.pos(e) or E)
						if (T - E).Magnitude > 6 then
							return
						end
						S.fx("bolt", { c = cZ, from = P + UP * H, to = T + UP })
						S.show("label", T + UP * 5, { tx = "ZZT!", c = cZ, size = 0.8 })
						S.hit(u, T, 3.5, 4 * k, { knock = 4, stun = 0.3, fx = item.fx, bag = rec })
					end, "bicchiere zap")
				end
				zap(1.15)
				zap(1.45)
				G.after(1.3, function()
					if not (S.alive(rec) and u.alive) then
						return
					end
					st.shake = 0.35
					S.say(P + UP * (H + 3), "TRABOCCA!", cW, 0.8)
					S.warn(S.ground(P + d * 4.5), 5, 0.75, cW)
				end, "bicchiere trabocca")
				G.after(2.05, function()
					if not (S.alive(rec) and u.alive) then
						return
					end
					st.shake = 0
					S.anim(0.25, function(a)
						st.tilt = math.pi / 2 * S.ease.out(a)
					end)
					local wave = S.part({ shape = "Wedge", size = Vector3.new(7, 1, 3), color = cW, transp = 0.2, life = 0.9 })
					local w0 = S.ground(P + d * 2)
					S.anim(0.5, function(a)
						local p = w0 + d * (6 * a)
						wave.Size = Vector3.new(7, 0.5 + 3 * math.sin(a * math.pi), 3)
						wave.CFrame = CFrame.lookAt(p + UP * wave.Size.Y / 2, p + UP * wave.Size.Y / 2 - d)
					end, function()
						S.fade(wave, 0.3)
					end)
					G.after(0.2, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						local W = S.ground(P + d * 4.5)
						S.show("label", W + UP * 6, { tx = "SPLASH!", c = cW, size = 1.2 })
						S.fx("geyser", { c = cW, pos = W, r = 5 })
						S.hit(u, W, 5, 9 * k, { knock = 32, up = 6, slow = 1.2, fx = item.fx, bag = rec })
					end, "bicchiere onda")
					G.after(0.6, function()
						st.free = true
						S.fade(glass, 0.4)
						S.fade(water, 0.2)
						S.fly(c1, c1.Position, c1.Position + UP * 8, 0.5, 0)
						S.fade(c1, 0.5)
						S.fade(c2, 0.3)
					end, "bicchiere via")
				end, "bicchiere rovescia")
			end, "tempesta_in_un_bicchiere")
		end,
	}
end
