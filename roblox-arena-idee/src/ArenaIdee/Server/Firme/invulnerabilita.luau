-- INVULNERABILITA' (stella F, potere): brilli tutto come sempre e i colpi quasi non ti fanno niente.
-- In piu' ogni proiettile nemico che ti arriva vicino si ferma a mezz'aria e diventa una stella dorata
-- che ti gira attorno ("PRESO!"); altre stelle nascono da sole, una ogni quarto di secondo. Poi le stelle si
-- mettono in fila sopra la tua testa, sul nemico si accende il cerchio e "RESTITUITO!": gli piovono addosso.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local GOLD = Color3.fromRGB(255, 215, 70)
	local MAX = 9

	local function run(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local bag = { item = item }
		local k = S.mul(item)
		local c = G.fxColor(item.fx, item.colors[1] or GOLD)
		local stars = {}
		local mode = "orbit"
		local nextAt = 0
		local function addStar(from)
			if #stars >= MAX then
				return
			end
			local p = S.part({ size = Vector3.new(0.8, 0.8, 0.8), color = c, neon = true, life = 3 })
			p.CFrame = CFrame.new(from or G.pos(u))
			stars[#stars + 1] = p
		end
		S.say(u.model, "INTOCCABILE!", c, 0.9)
		S.show("rainbow", u, { c = c, dur = 2 })
		S.loop(function(dt, t)
			if not u.alive then
				for i = 1, #stars do
					S.remove(stars[i])
				end
				return false
			end
			local me = G.pos(u)
			if mode == "orbit" then
				if t >= nextAt then
					nextAt = nextAt + 0.25
					addStar()
				end
				local list = S.projectiles(u, me, 10)
				for i = 1, #list do
					if #stars < MAX then
						addStar(list[i].pos)
						S.absorb(list[i])
						S.show("label", list[i].pos, { tx = "PRESO!", c = c })
					end
				end
			end
			for i = 1, #stars do
				local s = stars[i]
				if s.Parent and not s:GetAttribute("Away") then
					local goal
					if mode == "orbit" then
						local a = t * 4 + i / #stars * math.pi * 2
						goal = me + Vector3.new(math.cos(a) * 3.2, 1 + math.sin(t * 3 + i) * 0.6, math.sin(a) * 3.2)
					else
						goal = me + UP * 5 + Vector3.new((i - (#stars + 1) / 2) * 1.1, 0, 0)
					end
					s.CFrame = CFrame.new(s.Position:Lerp(goal, math.min(1, dt * 10))) * CFrame.Angles(t * 3, t * 4, 0)
				end
			end
			return t < 2.9
		end, 3)
		local spot
		S.seq({
			{ 1.3, function()
				if not u.alive then
					return
				end
				mode = "line"
				local t = G.nearestEnemy(u.team, G.pos(u), 40)
				spot = t and S.ground(G.pos(t)) or S.front(u, 12, ps.aim)
				S.warn(spot, 4, 0.7, c)
				S.say(spot + UP * 6, "RESTITUITO!", c, 1)
			end },
			{ 1.9, function()
				if not (u.alive and spot) then
					return
				end
				for i = 1, #stars do
					local s = stars[i]
					G.after((i - 1) * 0.06, function()
						if not (s.Parent and u.alive) then
							return
						end
						s:SetAttribute("Away", true)
						S.fly(s, s.Position, spot + UP * 0.5, 0.3, 3, function()
							S.remove(s)
							S.show("sparkle", spot, { c = c, n = 5 })
							S.hit(u, spot, 4, 2.5 * k, { knock = 15, up = 6, fx = item.fx, bag = bag })
						end)
					end, "stelle")
				end
			end },
		})
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w or not ps then
				return
			end
			run(ps, item)
		end,
	}
end
