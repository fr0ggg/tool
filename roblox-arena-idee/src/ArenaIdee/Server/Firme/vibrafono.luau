-- VIBRAFONO (stella I, aura): le scosse che saltano da un nemico all'altro restano. In piu' una lamina
-- d'argento vola e si pianta in piedi accanto al nemico. Davanti a te due battenti colpiscono la sua
-- gemella: "DING!" e la lamina lontana RISPONDE da sola, tremando sempre di piu' ("DIING..." "DIIIING!")
-- con un cerchio che ronza. Al terzo colpo trema cosi' tanto che scoppia in fulmini su chi le sta attorno.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local SILVER = Color3.fromRGB(205, 215, 230)
	local BLUE = Color3.fromRGB(90, 150, 255)

	local function resonate(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local e = S.enemy(u, 45)
		if not e then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local metal = item.colors[1] or SILVER
		local c = G.fxColor(item.fx, item.colors[2] or BLUE)
		local dir = G.flatDir(G.pos(u), G.pos(e))
		if dir.Magnitude < 0.1 then
			dir = Vector3.new(0, 0, -1)
		end
		local side = Vector3.new(-dir.Z, 0, dir.X)
		local A = G.pos(u) + dir * 3 + UP * 1.5
		local near = S.part({ size = Vector3.new(4, 0.3, 1.2), cf = S.face(A, side), color = metal, mat = "Metal", life = 3.4 })
		local heads, sticks = {}, {}
		for i = 1, 2 do
			heads[i] = S.part({ shape = "Ball", size = Vector3.new(0.9, 0.9, 0.9), color = c, life = 3.4 })
			sticks[i] = S.part({ size = Vector3.new(0.15, 0.15, 2.4), color = Color3.fromRGB(90, 60, 40), life = 3.4 })
		end
		local P = S.ground(G.pos(e))
		local B = P + side * 1.6
		local far = S.part({ size = Vector3.new(1.2, 5, 0.35), color = metal, mat = "Metal", life = 3.4 })
		local st = { amp = 0, press = 0, landed = false, pos = A }
		S.loop(function(dt, t)
			if not far.Parent then
				return false
			end
			-- i battenti si abbassano sulla lamina vicina
			for i = 1, 2 do
				local s = (i == 1) and -1 or 1
				local h = A + side * s * 0.9 + UP * (1.6 - st.press * 1.3)
				heads[i].CFrame = CFrame.new(h)
				sticks[i].CFrame = CFrame.lookAt(h - dir * 1.2 + UP * 0.6, h)
			end
			near.CFrame = S.face(A, side) * CFrame.Angles(0, 0, st.press * 0.05 * math.sin(t * 50))
			if st.landed then
				local wob = st.amp * math.sin(t * 34)
				far.CFrame = S.face(B, dir) * CFrame.Angles(0, 0, wob) * CFrame.new(0, 2.5, 0)
			else
				far.CFrame = CFrame.new(st.pos) * CFrame.Angles(t * 9, 0, 0)
			end
			return t < 3.3
		end, 3.4)
		S.warn(P, 5, 0.9, c)
		S.anim(0.4, function(a)
			st.pos = A:Lerp(B + UP * 2.5, a) + UP * (6 * 4 * a * (1 - a))
		end, function()
			st.landed = true
			S.show("label", B + UP * 6, { tx = "TOC!", c = metal, size = 0.7 })
		end)
		local function strike(word, amp)
			if not u.alive then
				return
			end
			S.anim(0.18, function(a)
				st.press = math.sin(a * math.pi)
			end)
			S.show("label", A + UP * 3, { tx = word, c = c, size = 0.7 })
			G.after(0.25, function()
				st.amp = amp
				S.show("ring", B + UP * 0.3, { c = c, r = 3 + amp * 10, dur = 0.5 })
				S.say(B + UP * 6, word, c, 0.5)
			end)
		end
		local function buzz(r, dmg)
			if not (u.alive and far.Parent) then
				return
			end
			S.hit(u, B, r, dmg * k, { knock = 0, slow = 0.6, fx = item.fx, bag = bag })
			S.show("sparkle", B + UP * 3, { c = c, n = 5, r = r * 0.5 })
		end
		S.seq({
			{ 0.55, function() strike("DING!", 0.06) end },
			{ 0.95, function() buzz(5, 2) end },
			{ 1.2, function()
				strike("DIING...", 0.16)
				S.warn(B, 7, 1.2, c)
			end },
			{ 1.6, function() buzz(6, 2) end },
			{ 1.85, function() strike("DIIIING!", 0.32) end },
			-- trema troppo: scoppia in fulmini
			{ 2.4, function()
				if not (u.alive and far.Parent) then
					return
				end
				S.show("label", B + UP * 7, { tx = "BZZZANG!", c = c, size = 1.3 })
				local _, list = S.hit(u, B, 7, 8 * k, { knock = 18, up = 8, stun = 0.6, fx = item.fx, bag = bag })
				for i = 1, math.min(3, #list) do
					S.fx("bolt", { c = c, from = B + UP * 5, to = G.pos(list[i].u) })
				end
				S.fx("nova", { c = c, pos = B + UP * 2, r = 7 })
				S.fade(far, 0.3)
				S.fade(near, 0.6)
				for i = 1, 2 do
					S.fade(heads[i], 0.6)
					S.fade(sticks[i], 0.6)
				end
			end },
		})
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			resonate(ps, item)
		end,
	}
end
