-- WEBCAM (stella L, build): la webcam che spia e spara col suo occhietto rosso resta. In piu' accanto a te
-- spunta una WEBCAM gigante sul suo piedistallo: la tendina della privacy scorre via, "CHI C'E'?", e la
-- lucina rossa si accende. Attorno al nemico compare un quadrato verde che lo insegue e poi si stringe su di
-- lui: "VOLTO RILEVATO!" (con il cerchio d'avviso). Poi "ZOOM!": l'obiettivo si allunga come un
-- cannocchiale fino a lui e gli da' una bella botta. Infine rientra e la tendina si richiude: "PRIVACY!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local BLACK = Color3.fromRGB(30, 30, 35)
	local RED = Color3.fromRGB(255, 40, 40)
	local GREEN = Color3.fromRGB(60, 255, 110)
	local GLASS = Color3.fromRGB(60, 90, 140)
	local RADII = { 1.5, 1.15, 0.8 }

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
			local k = S.mul(item)
			local cB = item.colors[1] or BLACK
			local cR = item.colors[2] or RED
			local c = G.fxColor(item.fx, GREEN)
			G.after(0.15, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local e = S.enemy(u, 50)
				local P0 = S.ground(e and G.pos(e) or spot)
				local d = G.flatDir(G.pos(u), P0)
				if d.Magnitude < 0.1 then
					d = dir
				end
				local side = Vector3.new(-d.Z, 0, d.X)
				local L = 3.4
				local W = S.ground(G.pos(u) + d * 2.5 - side * 2.5) + UP * 4.5
				S.part({ shape = "Cylinder", size = Vector3.new(4.5, 0.4, 0.4), color = cB, life = L, cf = CFrame.new(W - UP * 2.4) * CFrame.Angles(0, 0, math.pi / 2) })
				local body = S.part({ size = Vector3.new(3.4, 2.2, 1.8), color = cB, life = L })
				local light = S.part({ shape = "Ball", size = Vector3.new(0.4, 0.4, 0.4), color = Color3.fromRGB(60, 20, 20), neon = true, life = L })
				local shutter = S.part({ size = Vector3.new(1.8, 1.8, 0.2), color = Color3.fromRGB(120, 120, 128), life = L })
				local segs = {}
				for i = 1, 3 do
					segs[i] = S.part({ shape = "Cylinder", size = Vector3.new(0.8, RADII[i] * 2, RADII[i] * 2), color = (i == 3) and GLASS or cB, mat = (i == 3) and "Glass" or "SmoothPlastic", life = L })
				end
				local st = { aim = d, ext = 0, reach = 8, shut = 0 }
				S.loop(function()
					if not body.Parent then
						return false
					end
					local cf = S.face(W, st.aim)
					body.CFrame = cf
					light.CFrame = cf * CFrame.new(1.2, 0.75, -0.95)
					shutter.CFrame = cf * CFrame.new(-st.shut * 2, 0, -1.05)
					local along = CFrame.Angles(0, math.pi / 2, 0)
					for i = 1, 3 do
						local step = (st.reach / 3) * st.ext
						local len = 0.8 + step
						segs[i].Size = Vector3.new(len, RADII[i] * 2, RADII[i] * 2)
						segs[i].CFrame = cf * CFrame.new(0, 0, -1 - step * (i - 1) - len / 2) * along
					end
					return S.alive(rec)
				end, L)
				S.anim(0.3, function(a)
					st.shut = a
				end)
				S.say(body, "CHI C'E'?", cR, 0.7)
				-- il quadrato verde che insegue il volto
				local bars = {}
				for i = 1, 4 do
					bars[i] = S.part({ size = Vector3.new(0.25, 0.25, 0.25), color = c, neon = true, transp = 0.2, life = 1.6 })
				end
				local P = P0
				local box = { s = 7, track = true }
				S.loop(function()
					if not bars[1].Parent then
						return false
					end
					if box.track and e and e.alive then
						P = S.ground(G.pos(e))
					end
					local cf = S.face(P + UP * 3, G.flatDir(W, P))
					local h = box.s / 2
					bars[1].Size = Vector3.new(box.s, 0.25, 0.25)
					bars[2].Size = Vector3.new(box.s, 0.25, 0.25)
					bars[3].Size = Vector3.new(0.25, box.s, 0.25)
					bars[4].Size = Vector3.new(0.25, box.s, 0.25)
					bars[1].CFrame = cf * CFrame.new(0, h, 0)
					bars[2].CFrame = cf * CFrame.new(0, -h, 0)
					bars[3].CFrame = cf * CFrame.new(-h, 0, 0)
					bars[4].CFrame = cf * CFrame.new(h, 0, 0)
					st.aim = G.flatDir(W, P)
					return true
				end, 1.6)
				S.seq({
					{ 0.35, function()
						light.Color = cR
						S.anim(0.4, function(a)
							box.s = 7 - 3 * a
						end)
					end },
					{ 0.75, function()
						box.track = false
						st.reach = math.clamp((P - S.ground(W)).Magnitude - 1.5, 4, 30)
						S.say(P + UP * 7, "VOLTO RILEVATO!", c, 0.7)
						S.warn(P, 3, 0.7, c)
					end },
					{ 1.45, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						for i = 1, 4 do
							S.remove(bars[i])
						end
						S.show("label", W + UP * 3, { tx = "ZOOM!", c = cR, size = 1.2 })
						S.anim(0.12, function(a)
							st.ext = a
						end, function()
							if not (S.alive(rec) and u.alive) then
								return
							end
							S.flash(P + UP * 2, Color3.new(1, 1, 1), 4)
							S.show("label", P + UP * 6, { tx = "BONK!", c = c, size = 1.3 })
							S.hit(u, P, 3, 10 * k, { knock = 40, up = 10, stun = 0.4, fx = item.fx, bag = rec })
						end)
					end },
					{ 1.9, function()
						S.anim(0.4, function(a)
							st.ext = 1 - a
						end)
					end },
					{ 2.4, function()
						S.anim(0.3, function(a)
							st.shut = 1 - a
						end)
						light.Color = Color3.fromRGB(60, 20, 20)
						S.say(body, "PRIVACY!", cR, 0.7)
					end },
					{ 2.9, function()
						S.fade(body, 0.4)
						S.fade(shutter, 0.4)
						for i = 1, 3 do
							S.fade(segs[i], 0.4)
						end
					end },
				})
			end, "webcam")
		end,
	}
end
