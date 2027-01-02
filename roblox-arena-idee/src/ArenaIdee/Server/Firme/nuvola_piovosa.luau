-- NUVOLA PIOVOSA (stella H, strike): una nuvoletta grigia col broncio si mette sopra la testa del nemico
-- e lo segue ovunque vada ("TI SEGUO!"), con la sua ombra a terra, facendogli piovere addosso una
-- pioggerellina che rallenta. Poi si ferma, si attorciglia su se stessa come uno straccio ("STRIZZ!")
-- e gli rovescia addosso tutta l'acqua in un colpo: "SPLASH!". Svuotata torna bianca e lascia un arcobaleno.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local GRAY = Color3.fromRGB(110, 115, 130)
	local DARK = Color3.fromRGB(60, 62, 75)
	local RAIN = Color3.fromRGB(90, 160, 255)
	local WHITE = Color3.fromRGB(245, 248, 255)

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			local u = S.owner(rec)
			local item = rec.item
			rec.life = 4.6
			rec.expires = G.now() + 4.6
			if not (u and u.alive and u.root) then
				return
			end
			local k = S.mul(item)
			local c = G.fxColor(item.fx, item.colors[2] or RAIN)
			local H = 9
			local st = { pos = S.ground(spot or S.front(u, 14)), follow = true, twist = 0 }
			local cloud = S.model(item, { height = 3.5 })
			S.remove(cloud, 4.6)
			local shadow = S.part({ shape = "Cylinder", size = Vector3.new(0.15, 4, 4), color = DARK, transp = 0.5, life = 3 })
			local eyes = {}
			for i = 1, 3 do
				eyes[i] = S.part({ size = (i == 3) and Vector3.new(1.4, 0.25, 0.2) or Vector3.new(0.35, 0.5, 0.2), color = DARK, life = 4.6 })
			end
			local drops = {}
			for i = 1, 5 do
				drops[i] = S.part({ size = Vector3.new(0.15, 1.2, 0.15), color = c, neon = true, transp = 0.3, life = 3 })
			end
			local target
			S.loop(function(dt, t)
				if not (cloud.Parent and S.alive(rec)) then
					return false
				end
				if st.follow and target and target.alive then
					local g = S.ground(G.pos(target))
					st.pos = st.pos:Lerp(g, math.min(1, dt * 6))
				end
				local look = G.flatDir(st.pos, G.pos(u))
				local top = st.pos + UP * H
				local cf = S.face(top, look) * CFrame.Angles(0, st.twist, 0)
				S.place(cloud, cf)
				eyes[1].CFrame = cf * CFrame.new(-0.7, 0.3, -1.9)
				eyes[2].CFrame = cf * CFrame.new(0.7, 0.3, -1.9)
				eyes[3].CFrame = cf * CFrame.new(0, -0.6, -1.9) * CFrame.Angles(0, 0, (st.follow and 0 or 0.5))
				if shadow.Parent then
					shadow.CFrame = CFrame.new(st.pos + UP * 0.1) * CFrame.Angles(0, 0, math.pi / 2)
				end
				for i = 1, 5 do
					local dp = drops[i]
					if dp.Parent then
						local f = ((t * 2 + i / 5) % 1)
						local a = i * 1.3
						dp.CFrame = CFrame.new(st.pos + Vector3.new(math.cos(a) * 1.5, H - 1 - f * (H - 1), math.sin(a) * 1.5))
					end
				end
				return true
			end, 4.6)
			-- pioggerellina che segue il nemico
			local function drizzle()
				if not (S.alive(rec) and u.alive) then
					return
				end
				S.fx("drop", { pos = st.pos, c = c })
				S.hit(u, st.pos, 2.5, 2.5 * k, { knock = 0, slow = 1.5, fx = item.fx, bag = rec })
			end
			local P
			S.seq({
				{ 0.2, function()
					target = S.enemy(u, 55)
					S.say(cloud, "TI SEGUO!", GRAY, 0.9)
				end },
				{ 0.9, drizzle },
				{ 1.4, drizzle },
				-- si ferma e si strizza
				{ 1.8, function()
					st.follow = false
					P = st.pos
					S.say(cloud, "STRIZZ!", DARK, 0.7)
					S.warn(P, 5, 0.7, c)
					S.anim(0.7, function(a)
						st.twist = a * a * math.pi * 3
					end)
				end },
				-- SPLASH
				{ 2.5, function()
					if not (S.alive(rec) and u.alive and P) then
						return
					end
					local col = S.part({ shape = "Cylinder", size = Vector3.new(H, 6, 6), color = c, mat = "Glass", transp = 0.35, life = 0.6,
						cf = CFrame.new(P + UP * (H / 2)) * CFrame.Angles(0, 0, math.pi / 2) })
					S.fade(col, 0.5)
					S.show("label", P + UP * 6, { tx = "SPLASH!", c = c, size = 1.4 })
					S.fx("geyser", { pos = P, r = 3, c = c })
					S.hit(u, P, 5, 9 * k, { knock = 25, slow = 2.5, fx = item.fx, bag = rec })
					for i = 1, 5 do
						S.remove(drops[i])
					end
					S.remove(shadow)
				end },
				-- torna bianca: arcobaleno
				{ 3.1, function()
					if not cloud.Parent then
						return
					end
					for _, d in ipairs(cloud:GetDescendants()) do
						if d:IsA("BasePart") then
							d.Color = WHITE
						end
					end
					S.show("rainbow", P or st.pos, { c = c })
					S.say(cloud, "AAAH, CHE SOLLIEVO!", WHITE, 0.9)
				end },
				{ 4.0, function()
					if cloud.Parent then
						S.fade(cloud, 0.5)
						for i = 1, 3 do
							S.fade(eyes[i], 0.4)
						end
					end
				end },
			})
		end,
	}
end
