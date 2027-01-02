-- CASTELLO (stella B): il castello sale dal terreno attorno a te, torre dopo torre (ogni torre fa
-- tremare la terra), poi le mura tutte insieme con le bandiere. Sulle mura spuntano due arcieri che
-- gridano "MIRATE!" e tirano due raffiche sui cerchi segnati attorno ai nemici. Infine "GIU' IL PONTE!":
-- il ponte levatoio si abbatte sulla striscia davanti al portone e schiaccia chi c'e' sotto.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local WOOD = Color3.fromRGB(120, 80, 45)
	local SKIN = Color3.fromRGB(255, 205, 160)
	local GOLD = Color3.fromRGB(255, 215, 90)

	local function run(rec, spot, dir)
		local u = S.owner(rec)
		local item = rec.item
		local k = S.mul(item)
		local sz = math.clamp(item.size or 1, 0.8, 1.6)
		local stone = item.colors[1] or Color3.fromRGB(170, 170, 165)
		local dark = item.colors[2] or Color3.fromRGB(110, 110, 110)
		local flag = item.colors[3] or Color3.fromRGB(200, 40, 40)
		local center = S.ground(G.pos(u))
		local e = S.enemy(u, 30)
		if e then
			dir = G.flatDir(center, G.pos(e))
		end
		local base = S.face(center, dir)
		local W = 7 * sz -- meta' lato del cortile
		local TH = 10 * sz
		local WH = 6 * sz
		rec.parts = {}
		local function add(p)
			rec.parts[#rec.parts + 1] = p
			return p
		end
		-- sale dal terreno: parte da sotto e arriva in "cf"
		local function rise(p, cf, h, time)
			p.CFrame = cf - UP * h
			S.anim(time, function(a)
				if p.Parent then
					local wob = (1 - a) * 0.25
					p.CFrame = cf - UP * (h * (1 - S.ease.out(a))) + Vector3.new((math.random() - 0.5) * wob, 0, (math.random() - 0.5) * wob)
				end
			end, function()
				if p.Parent then
					p.CFrame = cf
				end
			end)
		end

		-- 1) le torri, una dopo l'altra
		local corners = { Vector3.new(-W, 0, W), Vector3.new(W, 0, W), Vector3.new(W, 0, -W), Vector3.new(-W, 0, -W) }
		for i = 1, 4 do
			S.seq({
				{ (i - 1) * 0.35, function()
					if not S.alive(rec) then
						return
					end
					local cf = base * CFrame.new(corners[i] + UP * (TH / 2)) * CFrame.Angles(0, 0, math.pi / 2)
					local tw = add(S.part({ shape = "Cylinder", size = Vector3.new(TH, 3.4 * sz, 3.4 * sz), color = stone, mat = "Cobblestone" }))
					rise(tw, cf, TH, 0.4)
					local gp = (base * CFrame.new(corners[i])).Position
					S.fx("uproot", { pos = gp, r = 3 })
					S.shake(gp, 1)
					local fl = add(S.part({ size = Vector3.new(0.15, 1.2, 1.8), color = flag, transp = 1, cf = base * CFrame.new(corners[i] + UP * (TH + 1)) }))
					G.after(0.45, function()
						if fl.Parent then
							fl.Transparency = 0
						end
					end, "bandiera")
				end },
			})
		end
		-- 2) le mura insieme (il lato davanti ha il portone)
		S.seq({
			{ 1.45, function()
				if not S.alive(rec) then
					return
				end
				local walls = {
					{ Vector3.new(0, WH / 2, W), Vector3.new(2 * W, WH, 1.2 * sz) },
					{ Vector3.new(-W, WH / 2, 0), Vector3.new(1.2 * sz, WH, 2 * W) },
					{ Vector3.new(W, WH / 2, 0), Vector3.new(1.2 * sz, WH, 2 * W) },
					{ Vector3.new(-W * 0.6, WH / 2, -W), Vector3.new(W * 0.8, WH, 1.2 * sz) },
					{ Vector3.new(W * 0.6, WH / 2, -W), Vector3.new(W * 0.8, WH, 1.2 * sz) },
					{ Vector3.new(0, WH * 0.85, -W), Vector3.new(W * 0.4, WH * 0.3, 1.2 * sz) },
				}
				for i = 1, #walls do
					local wl = add(S.part({ size = walls[i][2], color = (i == 6) and dark or stone, mat = "Brick" }))
					rise(wl, base * CFrame.new(walls[i][1]), WH, 0.5)
				end
				S.shake(center, 1.5)
				S.say(center + UP * (TH + 2), "IL CASTELLO!", GOLD, 1)
			end },
		})

		-- 3) gli arcieri sulle mura davanti
		local archers = {}
		S.seq({
			{ 2.1, function()
				if not S.alive(rec) then
					return
				end
				for i = 1, 2 do
					local x = (i == 1) and -W * 0.6 or W * 0.6
					local top = base * CFrame.new(x, WH + 0.8 * sz, -W)
					local body = add(S.part({ size = Vector3.new(1, 1.6, 0.7) * sz, color = flag, cf = top - UP * 2 }))
					local head = add(S.part({ shape = "Ball", size = Vector3.new(0.9, 0.9, 0.9) * sz, color = SKIN, cf = top - UP * 2 }))
					archers[i] = { body = body, head = head, top = top }
					S.anim(0.3, function(a)
						if body.Parent then
							body.CFrame = top - UP * (2 * (1 - S.ease.back(a)))
							head.CFrame = body.CFrame + UP * 1.25 * sz
						end
					end)
				end
				S.say(archers[1].head, "MIRATE!", GOLD, 0.8)
			end },
		})
		local function volley(n)
			if not (S.alive(rec) and archers[1]) then
				return
			end
			local list = G.targets(u.team, center, 32)
			local spots = {}
			for i = 1, math.min(3, #list) do
				spots[#spots + 1] = S.ground(G.pos(list[i].u))
			end
			if #spots == 0 then
				spots[1] = S.ground(center + dir * (W + 8))
			end
			for i = 1, #spots do
				S.warn(spots[i], 3.5, 0.75, flag)
			end
			S.say(archers[2].head, (n == 1) and "TIRATE!" or "ANCORA!", GOLD, 0.7)
			for i = 1, #spots do
				for j = 1, 2 do
					local ar = archers[j]
					if ar and ar.head.Parent then
						local from = ar.head.Position + UP * 0.5
						local land = spots[i] + Vector3.new((math.random() - 0.5) * 2, 0.3, (math.random() - 0.5) * 2)
						local arrow = S.part({ size = Vector3.new(0.2, 0.2, 2), color = WOOD, life = 2 })
						S.seq({
							{ 0.2 + j * 0.05, function()
								S.fly(arrow, from, land, 0.5, 5, function()
									S.fade(arrow, 0.6)
								end)
							end },
						})
					end
				end
				local p = spots[i]
				S.seq({
					{ 0.78, function()
						if S.alive(rec) then
							S.hit(u, p, 3.5, 6 * k, { bag = rec, fx = item.fx, knock = 20 })
						end
					end },
				})
			end
		end
		S.seq({
			{ 2.6, function()
				volley(1)
			end },
			{ 4.0, function()
				volley(2)
			end },
		})

		-- 4) il ponte levatoio si abbatte
		local L = 10 * sz
		local hinge = base * CFrame.new(0, 0.3, -W - 0.8 * sz)
		local fwd = base.LookVector
		S.seq({
			{ 5.2, function()
				if not S.alive(rec) then
					return
				end
				local bridge = add(S.part({ size = Vector3.new(W * 0.75, L, 0.6 * sz), color = WOOD, mat = "WoodPlanks", cf = hinge * CFrame.new(0, L / 2, 0) }))
				S.say(hinge.Position + UP * (WH + 3), "GIU' IL PONTE!", GOLD, 1)
				local mid = S.ground(hinge.Position + fwd * (L / 2))
				S.warn(mid, L / 2 + 1, 0.9, flag)
				S.fx("line", { from = hinge.Position, to = hinge.Position + fwd * L, c = flag, w = W * 0.75 })
				S.seq({
					{ 0.9, function()
						if not (S.alive(rec) and bridge.Parent) then
							return
						end
						S.anim(0.3, function(a)
							if bridge.Parent then
								bridge.CFrame = hinge * CFrame.Angles(-(math.pi / 2) * a * a, 0, 0) * CFrame.new(0, L / 2, 0)
							end
						end, function()
							if not S.alive(rec) then
								return
							end
							S.line(u, hinge.Position, hinge.Position + fwd * L, W * 0.4 + 1, 14 * k, { bag = rec, fx = item.fx, knock = 50, stun = 0.8 })
							S.fx("quake", { pos = mid, r = L })
							S.show("label", mid, { tx = "SBADABAM!", c = GOLD })
							S.show("smoke", mid, { c = Color3.fromRGB(200, 190, 170), n = 8 })
							S.shake(mid, 2)
						end)
					end },
				})
			end },
			-- finale: il castello sprofonda
			{ 8.2, function()
				if not S.alive(rec) then
					return
				end
				S.say(center + UP * (TH + 2), "CHIUSO!", GOLD, 0.8)
				for i = 1, #rec.parts do
					local p = rec.parts[i]
					if p.Parent then
						local cf = p.CFrame
						S.anim(0.8, function(a)
							if p.Parent then
								p.CFrame = cf - UP * (TH * 1.2 * a * a)
							end
						end, function()
							S.remove(p)
						end)
					end
				end
				S.fx("uproot", { pos = center, r = W })
			end },
		})
	end

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			local u = S.owner(rec)
			rec.life = 9.5
			rec.expires = G.now() + 9.5
			run(rec, spot or S.front(u, 9), dir or S.dir(u))
		end,
		onEnd = function(rec)
			if rec.parts then
				for i = 1, #rec.parts do
					local p = rec.parts[i]
					if p and p.Parent then
						S.fade(p, 0.4)
					end
				end
			end
		end,
	}
end
