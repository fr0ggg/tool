-- CASSETTO (stella L, throw): il cassetto che sputa di tutto e confonde vola come sempre. In piu' accanto al
-- nemico sale da terra un comodino col CASSETTO stracolmo che non si chiude mai: "SBAM!" lo chiudi e lui
-- "SBONG!" si riapre e sputa calzini e pile addosso al nemico. "SBAM!" di nuovo, trema, trema... finche'
-- il cassetto schizza fuori tutto intero e gli si rovescia addosso: "TUTTO FUORI!" (ogni colpo ha il cerchio).
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local WOOD = Color3.fromRGB(190, 150, 100)
	local DARK = Color3.fromRGB(120, 80, 45)
	local STUFF = {
		{ Vector3.new(0.8, 0.7, 1.8), Color3.fromRGB(240, 90, 120), nil, Vector3.new(-0.7, 0.5, 0.2) },
		{ Vector3.new(1.4, 0.6, 0.6), Color3.fromRGB(40, 40, 45), "Cylinder", Vector3.new(0.6, 0.45, -0.5) },
		{ Vector3.new(0.9, 0.7, 1.6), Color3.fromRGB(90, 170, 240), nil, Vector3.new(0.5, 0.6, 0.7) },
		{ Vector3.new(0.15, 1.2, 1.2), Color3.fromRGB(250, 200, 40), "Cylinder", Vector3.new(-0.3, 0.8, -0.8) },
	}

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
			S.base(u, item, { pos = spot }, rec.ps)
			local k = S.mul(item)
			local cW = item.colors[1] or WOOD
			local cD = item.colors[2] or DARK
			local c = G.fxColor(item.fx, Color3.fromRGB(200, 120, 255))
			G.after(0.2, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local e = S.enemy(u, 60)
				local P = S.ground(e and G.pos(e) or spot)
				local d = G.flatDir(G.pos(u), P)
				if d.Magnitude < 0.1 then
					d = dir
				end
				local o = Vector3.new(-d.Z, 0, d.X)
				local B = S.ground(P - o * 5.5)
				local F = CFrame.lookAt(B, B + o)
				local L = 3.4
				local box = S.part({ size = Vector3.new(3.6, 2.6, 3.6), color = cD, mat = "Wood", life = L })
				local tray = S.part({ size = Vector3.new(3, 0.25, 3), color = cW, mat = "Wood", life = L })
				local front = S.part({ size = Vector3.new(3.4, 1.4, 0.3), color = cW, mat = "Wood", life = L })
				local knob = S.part({ shape = "Ball", size = Vector3.new(0.6, 0.6, 0.6), color = Color3.fromRGB(230, 200, 90), mat = "Metal", life = L })
				local stuff = {}
				for i = 1, #STUFF do
					local s = STUFF[i]
					stuff[i] = S.part({ size = s[1], color = s[2], shape = s[3], mat = "Fabric", life = L })
				end
				local st = { rise = 0, open = 0, shake = 0, fly = 0 }
				local away = (P + UP * 1.5) - (B + UP * 1.6 + o * 2.4)
				S.loop(function(dt, t)
					if not box.Parent then
						return false
					end
					local sh = math.sin(t * 60) * 0.12 * st.shake
					box.CFrame = F * CFrame.new(sh, 1.3 - 2.8 * (1 - st.rise), 0)
					local base = F * CFrame.new(sh, 1.6 - 2.8 * (1 - st.rise), -st.open * 2.4)
					if st.fly > 0 then
						local a = st.fly
						base = CFrame.new(base.Position + away * a + UP * (6 * a * (1 - a))) * (base - base.Position)
							* CFrame.Angles(-a * math.pi, 0, 0)
					end
					tray.CFrame = base
					front.CFrame = base * CFrame.new(0, 0.3, -1.65)
					knob.CFrame = base * CFrame.new(0, 0.3, -1.95)
					for i = 1, #stuff do
						local s = STUFF[i]
						local pop = math.max(0, math.sin(t * 25 + i)) * 0.4 * st.shake
						stuff[i].CFrame = base * CFrame.new(s[4] + UP * pop) * CFrame.Angles(0, i, 0)
					end
					return true
				end, L)
				st.open = 1
				S.anim(0.3, function(a)
					st.rise = S.ease.back(a)
				end)
				S.say(box, "NON SI CHIUDE!", c, 0.8)
				local function lock(r, at)
					if e and e.alive then
						P = S.ground(G.pos(e))
					end
					S.warn(P, r, at, c)
				end
				local function spit(dmg, conf)
					if not (S.alive(rec) and u.alive) then
						return
					end
					S.show("props", B + UP * 2 + o * 2.5, { mode = "ball", c = c, c2 = cW, n = 8, size = 0.5 })
					S.show("label", P + UP * 5.5, { tx = "SBONG!", c = c, size = 1 })
					local _, list = S.hit(u, P, 3.5, dmg * k, { knock = 10, fx = item.fx, bag = rec })
					for i = 1, #(list or {}) do
						S.status(list[i].u, "confuse", conf, 1, u)
					end
				end
				S.seq({
					{ 0.4, function()
						S.anim(0.1, function(a)
							st.open = 1 - a
						end)
						S.show("label", B + UP * 4, { tx = "SBAM!", c = cW, size = 0.8 })
						st.shake = 0.6
						lock(3.5, 0.75)
					end },
					{ 1.15, function()
						st.shake = 0
						S.anim(0.08, function(a)
							st.open = a
						end)
						spit(2.5, 0.6)
					end },
					{ 1.4, function()
						S.anim(0.1, function(a)
							st.open = 1 - a
						end)
						S.show("label", B + UP * 4, { tx = "SBAM!", c = cW, size = 0.8 })
						st.shake = 1.4
						lock(4.5, 0.85)
						S.say(box, "...TRR... TRR...", cD, 0.7)
					end },
					{ 2.15, function()
						st.shake = 0
						away = (P + UP * 1.5) - (B + UP * 1.6 + o * 2.4)
						st.open = 1
						S.anim(0.1, function(a)
							st.fly = a
						end)
					end },
					{ 2.25, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.show("label", P + UP * 6.5, { tx = "TUTTO FUORI!", c = c, size = 1.3 })
						S.show("props", P + UP * 3, { mode = "ball", c = c, c2 = cW, n = 14, size = 0.6 })
						S.fx("poof", { c = cW, pos = P + UP, r = 4 })
						local _, list = S.hit(u, P, 4.5, 6 * k, { knock = 14, up = 12, fx = item.fx, bag = rec })
						for i = 1, #(list or {}) do
							S.status(list[i].u, "confuse", 1.5, 1, u)
						end
					end },
					{ 2.7, function()
						S.fade(box, 0.4)
						S.fade(tray, 0.4)
						S.fade(front, 0.4)
						S.fade(knob, 0.4)
						for i = 1, #stuff do
							S.fade(stuff[i], 0.4)
						end
					end },
				})
			end, "cassetto")
		end,
	}
end
