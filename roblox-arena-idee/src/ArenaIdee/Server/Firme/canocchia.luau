-- CANOCCHIA (stella J, melee): i pugni velocissimi restano. Al primo colpo e poi ogni terzo, accanto al
-- nemico spunta una canocchia gigante con gli occhi a periscopio che cambiano colore. Carica la clava
-- ("CRIC...") e "TIC!": un pugno cosi' veloce che lascia una bolla d'acqua attorno al nemico. La bolla
-- trema un attimo... poi implode con un lampo e un arcobaleno: "POP-FLASH!", e il nemico vola via.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local WHITE = Color3.fromRGB(240, 250, 255)

	local function punch(ps, item, w)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local e = S.enemy(u, 30)
		if not e then
			return
		end
		w.cavBusy = G.now() + 1.9
		local k = S.mul(item)
		local teal = item.colors[1] or Color3.fromRGB(60, 190, 170)
		local orange = item.colors[2] or Color3.fromRGB(255, 140, 50)
		local c = G.fxColor(item.fx, orange)
		local P = S.ground(G.pos(e))
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.1 then
			d = S.dir(u, ps.aim)
		end
		local Q = P - d * 5.5 + UP * 2.2
		local arm = S.part({ size = Vector3.new(0.9, 0.9, 3), color = teal, life = 2 })
		local club = S.part({ shape = "Ball", size = Vector3.new(1.8, 1.8, 1.8), color = orange, life = 2 })
		local body = S.part({ size = Vector3.new(1.6, 1.4, 2.4), color = teal, life = 2 })
		local eyes = {}
		for i = 1, 2 do
			eyes[i] = {
				S.part({ shape = "Cylinder", size = Vector3.new(1.4, 0.25, 0.25), color = teal, life = 2 }),
				S.part({ shape = "Ball", size = Vector3.new(0.7, 0.7, 0.7), color = WHITE, neon = true, life = 2 }),
			}
		end
		local st = { ang = 2.4 }
		local base = S.face(Q, d)
		S.loop(function(dt, tt)
			if not club.Parent then
				return false
			end
			body.CFrame = base * CFrame.new(0, -0.6, 1.4)
			local sh = base * CFrame.Angles(st.ang, 0, 0)
			arm.CFrame = sh * CFrame.new(0, 0, -1.5)
			club.CFrame = sh * CFrame.new(0, 0, -3.3)
			for i = 1, 2 do
				local x = (i == 1) and -0.5 or 0.5
				local top = base * CFrame.new(x, 0.9 + math.sin(tt * 6 + i) * 0.15, 1.2)
				eyes[i][1].CFrame = top * CFrame.new(0, -0.6, 0) * CFrame.Angles(0, 0, math.pi / 2)
				eyes[i][2].CFrame = top
				eyes[i][2].Color = Color3.fromHSV((tt * 1.5 + i * 0.3) % 1, 0.8, 1)
			end
			return true
		end, 2)
		S.say(Q + UP * 2, "CRIC...", c, 0.6)
		S.warn(P, 3, 0.6, c)
		local bubble
		S.seq({
			-- TIC! il pugno lampo
			{ 0.6, function()
				if not u.alive then
					return
				end
				S.anim(0.06, function(a)
					st.ang = 2.4 * (1 - a)
				end)
				S.show("label", P + UP * 5, { tx = "TIC!", c = c, size = 1 })
				S.hit(u, P, 3, 6 * k, { knock = 6, fx = item.fx, bag = w })
				bubble = S.part({ shape = "Ball", size = Vector3.new(5, 5, 5), color = WHITE, mat = "Glass", transp = 0.55, life = 1.3, cf = CFrame.new(P + UP * 2.5) })
				S.loop(function(dt, tt)
					if not bubble.Parent then
						return false
					end
					local s = 5 + math.sin(tt * 28) * 0.35
					bubble.Size = Vector3.new(s, s, s)
					return tt < 0.55
				end, 0.6)
				S.warn(P, 3.5, 0.6, WHITE)
				S.say(P + UP * 6, "BLUB?", WHITE, 0.5)
			end },
			-- la bolla implode: POP-FLASH!
			{ 1.2, function()
				if bubble and bubble.Parent then
					S.anim(0.1, function(a)
						local s = math.max(0.2, 5 * (1 - a))
						bubble.Size = Vector3.new(s, s, s)
					end, function()
						S.remove(bubble)
					end)
				end
				if not u.alive then
					return
				end
				S.flash(P + UP * 2.5, WHITE, 6)
				S.show("rainbow", P, { c = c, r = 5 })
				S.show("label", P + UP * 6, { tx = "POP-FLASH!", c = WHITE, size = 1.2 })
				S.hit(u, P, 3.5, 6 * k, { knock = 26, up = 12, stun = 0.5, fx = item.fx, bag = w })
				S.anim(0.2, function(a)
					st.ang = -0.3 * a
				end)
			end },
			{ 1.5, function()
				S.fade(arm, 0.3)
				S.fade(club, 0.3)
				S.fade(body, 0.3)
				for i = 1, 2 do
					S.fade(eyes[i][1], 0.3)
					S.fade(eyes[i][2], 0.3)
				end
			end },
		})
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 3 ~= 1 or G.now() < (w.cavBusy or 0) then
				return
			end
			punch(ps, item, w)
		end,
	}
end
