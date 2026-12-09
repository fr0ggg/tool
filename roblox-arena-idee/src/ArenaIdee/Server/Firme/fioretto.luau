-- FIORETTO (stella H, melee): gli affondi velocissimi restano. Al primo colpo e poi ogni quarto per terra
-- si stende la PEDANA DA SCHERMA fino al nemico e sopra di te si accende il segnapunti con tre lampadine.
-- "IN GUARDIA!": la lama diventa un lungo ago di luce che fa tre affondi lampo lungo la pedana. Ogni
-- stoccata a segno accende una lampadina verde ("TOCCATO!"); tre su tre: "VITTORIA!" e coriandoli.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local OFF = Color3.fromRGB(70, 70, 85)
	local ON = Color3.fromRGB(80, 255, 120)
	local PISTE = Color3.fromRGB(235, 235, 245)

	local function duel(ps, item, w)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local e = S.enemy(u, 40)
		local goal = e and S.ground(G.pos(e)) or S.aim(u, ps.aim, 24)
		local k = S.mul(item)
		local c = G.fxColor(item.fx, item.colors[1] or Color3.fromRGB(220, 230, 255))
		local from = S.ground(G.pos(u))
		local d = G.flatDir(from, goal)
		if d.Magnitude < 0.5 then
			d = Vector3.new(0, 0, -1)
		end
		local side = Vector3.new(-d.Z, 0, d.X)
		local LEN = math.clamp((goal - from).Magnitude + 6, 14, 30)
		local mid = from + d * (LEN / 2) + UP * 0.06
		-- la pedana (l'avviso: resta accesa per tutte e tre le stoccate)
		S.part({ size = Vector3.new(3, 0.1, LEN), cf = S.face(mid, d), color = PISTE, transp = 0.35, life = 2.6 })
		S.part({ size = Vector3.new(0.2, 0.14, LEN), cf = S.face(mid + side * 1.5, d), color = c, neon = true, life = 2.6 })
		S.part({ size = Vector3.new(0.2, 0.14, LEN), cf = S.face(mid - side * 1.5, d), color = c, neon = true, life = 2.6 })
		S.warn(from + d * (LEN - 4), 3, 0.7, c)
		-- il segnapunti sopra la testa, con tre lampadine
		local board = S.part({ size = Vector3.new(4.4, 1.5, 0.3), color = Color3.fromRGB(30, 30, 40), life = 2.6 })
		local lamps = {}
		for i = 1, 3 do
			lamps[i] = S.part({ shape = "Ball", size = Vector3.new(0.9, 0.9, 0.9), color = OFF, neon = true, life = 2.6 })
		end
		S.loop(function()
			if not (board.Parent and u.alive and u.root) then
				return false
			end
			local top = u.root.Position + UP * 4.5
			board.CFrame = S.face(top, d)
			for i = 1, 3 do
				lamps[i].CFrame = CFrame.new(top + side * ((i - 2) * 1.35) - d * 0.3)
			end
			return true
		end, 2.6)
		S.say(u.model, "IN GUARDIA!", c, 0.7)
		-- l'ago di luce che esce dall'inizio della pedana
		local needle = S.part({ size = Vector3.new(0.25, 0.25, 0.2), color = c, neon = true, transp = 1, life = 2.6 })
		local a = from + UP * 2.5
		local b = from + d * LEN + UP * 2.5
		local score = 0
		for n = 1, 3 do
			S.seq({ { 0.7 + (n - 1) * 0.5, function()
				if not (u.alive and needle.Parent) then
					return
				end
				needle.Transparency = 0
				S.anim(0.12, function(t)
					local L = math.max(0.2, LEN * t)
					needle.Size = Vector3.new(0.25, 0.25, L)
					needle.CFrame = CFrame.lookAt(a + d * (L / 2), b)
				end, function()
					needle.Transparency = 1
				end)
				local last = n == 3
				local hits = S.line(u, a, b, 1.8, (last and 7 or 5) * k, { knock = last and 30 or 8, up = last and 8 or nil, fx = item.fx, bag = w })
				S.fx("line", { c = c, from = a, to = b, w = 0.3 })
				if hits > 0 and lamps[score + 1] then
					score = score + 1
					lamps[score].Color = ON
					S.show("label", b + UP * 3, { tx = "TOCCATO!", c = ON, size = 0.9 })
				end
				if last then
					if score >= 3 then
						S.show("label", b + UP * 5, { tx = "VITTORIA!", c = Color3.fromRGB(255, 220, 80), size = 1.3 })
						S.show("confetti", b, { c = c, c2 = ON })
					else
						S.say(u.model, "ALLA PROSSIMA!", c, 0.8)
					end
				end
			end } })
		end
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 4 ~= 1 or G.now() < (w.duelBusy or 0) then
				return
			end
			w.duelBusy = G.now() + 2.6
			duel(ps, item, w)
		end,
	}
end
