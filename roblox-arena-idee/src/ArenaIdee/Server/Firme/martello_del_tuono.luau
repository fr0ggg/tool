-- MARTELLO DEL TUONO (stella B, arma da lancio): al lancio alzi il martello al cielo e un fulmine lo
-- carica ("CARICA!"). Poi lo scagli nel cerchio segnato: atterra con un tuono e resta piantato, sputando
-- scariche verso chi gli sta vicino (ogni scarica prima segna il bersaglio). Infine "TORNA!": la riga del
-- ritorno si accende e il martello vola indietro fulminando chi incontra, fino alla tua mano.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local VOLT = Color3.fromRGB(120, 210, 255)
	local WHITE = Color3.fromRGB(240, 250, 255)

	local function hideHeld(ps)
		local held = ps.held
		if not (held and held.Parent) then
			return nil
		end
		local saved = {}
		for _, d in ipairs(held:GetDescendants()) do
			if d:IsA("BasePart") then
				saved[#saved + 1] = { d, d.Transparency }
				d.Transparency = 1
			end
		end
		return saved
	end
	local function showHeld(saved)
		if saved then
			for i = 1, #saved do
				if saved[i][1].Parent then
					saved[i][1].Transparency = saved[i][2]
				end
			end
		end
	end

	local function storm(ps, item, w)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return false
		end
		local k = S.mul(item)
		local sz = math.clamp(item.size or 1, 0.7, 2)
		local c = G.fxColor(item.fx, VOLT)
		local land = S.ground(S.aim(u, ps.aim, 32))
		local R = 6 * sz
		local opts = { bag = w, fx = item.fx, knock = 35 }
		item.ready = math.max(item.ready or 0, G.now() + 3.6)

		-- 1) al cielo: il fulmine carica il martello
		local hand = u.root.Position + UP * 3
		S.fx("bolt", { big = true, c = c, from = hand + UP * 40, to = hand })
		S.flash(hand, c, 5)
		S.say(u.model, "CARICA!", c, 0.8)
		S.fx("aura", { model = u.model, c = c, r = 4, time = 0.7 })
		S.warn(land, R, 1.1, c)

		local saved = hideHeld(ps)
		local hammer = nil
		local hpos = hand
		local function park(p, upright)
			if hammer and hammer.Parent then
				if upright then
					S.place(hammer, CFrame.new(p) * CFrame.Angles(math.pi, 0, 0))
				else
					S.place(hammer, CFrame.new(p) * CFrame.Angles(G.now() * 14, 0, 0))
				end
			end
		end

		S.seq({
			-- 2) il lancio, con la scia elettrica
			{ 0.7, function()
				if not (u.alive and u.root) then
					showHeld(saved)
					return
				end
				hammer = S.prop("hammer", "war", { item.colors[1], item.colors[2] or item.colors[1] }, 3.4 * sz)
				local from = u.root.Position + UP * 2
				local to = land + UP * (3.4 * sz)
				S.say(u.model, "VA'!", c, 0.5)
				S.anim(0.4, function(a)
					hpos = from:Lerp(to, a) + UP * (6 * 4 * a * (1 - a))
					park(hpos, false)
				end, function()
					hpos = to
					park(hpos, true)
					S.fx("bolt", { big = true, c = c, from = land + UP * 45, to = land })
					S.fx("crater", { pos = land, r = 3 * sz })
					S.shake(land, 2)
					S.show("label", land, { tx = "KRAKA-BUM!", c = c })
					S.hit(u, land, R, 10 * k, opts)
				end)
			end },
			-- 3) piantato: due scariche verso chi e' vicino (segnate prima)
			{ 1.3, function()
				if not (hammer and hammer.Parent) then
					return
				end
				S.say(hpos + UP * 2, "BZZZT!", WHITE, 0.9)
				for pulse = 0, 1 do
					local marked = {}
					S.seq({
						{ pulse * 0.6, function()
							local list = G.targets(u.team, land, 14)
							for i = 1, math.min(3, #list) do
								local o = list[i].u
								marked[#marked + 1] = o
								S.warn(S.ground(G.pos(o)), 2.5, 0.5, c)
							end
						end },
						{ pulse * 0.6 + 0.5, function()
							if not (hammer and hammer.Parent) then
								return
							end
							for i = 1, #marked do
								local o = marked[i]
								if o.alive and (G.pos(o) - land).Magnitude < 17 then
									S.fx("bolt", { c = c, from = hpos, to = G.pos(o) })
									S.hitOne(u, o, 4 * k, opts)
								end
							end
						end },
					})
				end
			end },
			-- 4) "TORNA!": la riga del ritorno
			{ 2.5, function()
				if not (hammer and hammer.Parent and u.alive and u.root) then
					return
				end
				S.say(u.model, "TORNA!", c, 0.7)
				S.fx("line", { from = hpos, to = u.root.Position, c = c, w = 0.5 })
				S.warn(S.ground((hpos + u.root.Position) / 2), 3, 0.5, c)
			end },
			{ 3.0, function()
				if not (hammer and hammer.Parent) then
					showHeld(saved)
					return
				end
				if not (u.alive and u.root) then
					S.remove(hammer)
					showHeld(saved)
					return
				end
				local from = hpos
				local prev = from
				local seen = {}
				S.anim(0.45, function(a)
					if not (u.alive and u.root) then
						return
					end
					hpos = from:Lerp(u.root.Position + UP * 1.5, S.ease.inOut(a))
					park(hpos, false)
					local hits = S.sweep(u, prev, hpos, 2.5 * sz, 6 * k, opts, seen)
					for i = 1, #hits do
						S.fx("bolt", { c = c, from = hpos, to = G.pos(hits[i]) })
					end
					prev = hpos
				end, function()
					S.remove(hammer)
					showHeld(saved)
					if u.alive and u.root then
						S.flash(u.root.Position, c, 4)
						S.say(u.model, "CRACK! PRESO!", c, 0.7)
					end
				end)
			end },
		})
		return true
	end

	return {
		route = "weapon",
		replaceUse = function(ps, item, w)
			if not w or (w.n or 0) % 2 ~= 1 then
				return false
			end
			return storm(ps, item, w)
		end,
	}
end
