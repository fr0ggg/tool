-- TOSTAPANE (stella D, arma): le fette normali restano. Ogni sesto tiro il tostapane si scalda: sopra
-- di te due resistenze passano da grigie a rosse fuoco ("BZZZ..."), poi "DING!": due fette dorate
-- schizzano altissime e ricadono di taglio sui cerchi segnati attorno al nemico ("TUNK!"). La terza
-- fetta e' bruciata: nera e fumante, cade sul nemico e fa una nuvola di fumo nero che lo acceca.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local COLD = Color3.fromRGB(90, 90, 95)
	local HOT = Color3.fromRGB(255, 70, 30)
	local TOAST = Color3.fromRGB(205, 145, 70)
	local BURNT = Color3.fromRGB(35, 25, 20)

	local function toast(ps, item, w)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local k = S.mul(item)
		local aimAt = (ps.aim and ps.aim.pos) or S.front(u, 20)
		local t = G.nearestEnemy(u.team, aimAt, 18) or S.enemy(u, 40)
		if not t then
			return
		end
		-- le resistenze che si arroventano
		local coils = {}
		for i = 1, 2 do
			coils[i] = S.part({ size = Vector3.new(0.25, 0.25, 2), color = COLD, life = 1.3 })
		end
		S.say(u.model, "BZZZ...", HOT, 0.9)
		S.anim(1, function(a)
			if not u.alive then
				return
			end
			local f = S.dir(u, ps.aim)
			local side = Vector3.new(-f.Z, 0, f.X)
			for i = 1, 2 do
				if coils[i].Parent then
					local p = G.pos(u) + UP * 4.5 + side * ((i == 1) and -0.4 or 0.4)
					coils[i].CFrame = CFrame.lookAt(p, p + f)
					coils[i].Color = COLD:Lerp(HOT, a)
					coils[i].Material = (a > 0.6) and Enum.Material.Neon or Enum.Material.Metal
				end
			end
		end)

		local function slice(color, from, to, time, dmg, burnt)
			local s = S.part({ size = Vector3.new(2, 2.2, 0.4), color = color, mat = "Sand", life = time + 1.5 })
			S.fly(s, from, to + UP * 1.1, time, 22, function()
				if not u.alive then
					return
				end
				-- di taglio, piantata nel prato
				s.CFrame = CFrame.new(to + UP * 1.1) * CFrame.Angles(0, math.random() * 6, 0)
				S.fade(s, 1.2)
				local opts = { knock = 15, stun = 0.4, fx = item.fx, bag = w }
				if burnt then
					opts = { knock = 5, fx = item.fx, bag = w }
				end
				local n, list = S.hit(u, to, 3, dmg * k, opts)
				if burnt then
					S.fx("cloud", { c = BURNT, pos = to + UP * 2, r = 5, time = 2.2 })
					S.show("smoke", to + UP, { c = BURNT, n = 10 })
					for i = 1, #list do
						S.status(list[i].u, "confuse", 1.8, 1, u)
						S.show("tint", list[i].u, { c = BURNT, dur = 1.8 })
					end
					S.say(to + UP * 4, "BRUCIATA!", Color3.fromRGB(200, 200, 200), 1)
				else
					S.show("label", to + UP * 3, { tx = "TUNK!", c = TOAST })
				end
			end, 1.25)
		end

		S.seq({
			-- DING! due fette dorate di taglio
			{ 1.0, function()
				if not (u.alive and t.alive) then
					return
				end
				S.show("label", G.pos(u) + UP * 6, { tx = "DING!", c = Color3.new(1, 1, 1) })
				local tp = S.ground(G.pos(t))
				local side = Vector3.new(-S.dir(u).Z, 0, S.dir(u).X)
				local spots = { tp + side * 1.6, tp - side * 1.6 }
				for i = 1, 2 do
					S.warn(spots[i], 3, 0.9, TOAST)
					slice(TOAST, G.pos(u) + UP * 4.5, spots[i], 0.9, 7, false)
				end
			end },
			-- la terza, bruciata
			{ 1.4, function()
				if not (u.alive and t.alive) then
					return
				end
				local tp = S.ground(G.pos(t))
				S.warn(tp, 3.5, 1.0, BURNT)
				S.say(u.model, "OPS... BRUCIATA", BURNT, 0.8)
				slice(BURNT, G.pos(u) + UP * 4.5, tp, 1.0, 4, true)
			end },
		})
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if w and (w.n or 0) % 6 == 0 then
				toast(ps, item, w)
			end
		end,
	}
end
