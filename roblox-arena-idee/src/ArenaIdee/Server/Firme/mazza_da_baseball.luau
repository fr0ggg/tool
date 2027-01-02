-- MAZZA DA BASEBALL (stella C, arma): i colpi normali restano. Al primo colpo e poi ogni quarto
-- "BATTUTA!": ti lanci una pallina in aria, a terra si accende la corsia del tiro e... TOCK! la batti
-- dritta verso la mira. Chi viene preso dalla pallina fa un fuoricampo: vola in cielo e lassu' brilla
-- una stellina con un "DING!", mentre sopra di te compare il tabellone "FUORICAMPO!".
-- Se la pallina non prende nessuno rotola via: "MANCATA... UFFA!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local WHITE = Color3.fromRGB(250, 250, 245)
	local STAR = Color3.fromRGB(255, 230, 90)

	-- punto di partenza dalla mano (nel sim la bocca dell'arma a volte e' lontana: davanti al petto)
	local function handPos(u, dir)
		local chest = u.root.Position + UP * 0.8
		local m = G.muzzle and G.muzzle(u)
		if not m or (m - chest).Magnitude > 8 then
			m = chest + dir * 1.8
		end
		return m
	end

	local function homeRun(ps, item, w)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return false
		end
		local k = S.mul(item)
		local c = G.fxColor(item.fx, WHITE)
		local dir = S.dir(u, ps.aim)
		local range = 30
		item.ready = math.max(item.ready or 0, G.now() + 1.4)
		S.say(u.model, "BATTUTA!", STAR, 0.8)
		-- corsia del tiro (avviso)
		for i = 1, 4 do
			S.warn(S.ground(G.pos(u) + dir * (i * 7)), 2.5, 1.05, c)
		end
		-- pallina lanciata in aria
		local ball = S.part({ size = Vector3.new(0.7, 0.7, 0.7), shape = "Ball", color = WHITE, life = 3 })
		local up0 = handPos(u, dir) + dir * 0.5
		S.fly(ball, up0, up0 + UP * 3, 0.65, 0)

		S.seq({
			{ 0.7, function()
				if not (u.alive and u.root and ball.Parent) then
					S.remove(ball)
					return
				end
				S.fx("swing", { model = u.model, c = c, arc = 160, reach = 4, n = 1 })
				S.show("label", G.pos(u) + dir * 2 + UP * 3, { tx = "TOCK!", c = WHITE })
				local from = ball.Position
				local to = from + dir * range
				local prev = from
				local hit = nil
				local seen = {}
				S.anim(0.35, function(a)
					if not ball.Parent or hit then
						return
					end
					local p = from:Lerp(to, a)
					ball.CFrame = CFrame.new(p)
					local got = S.sweep(u, prev, p, 1.6, 12 * k, { knock = 10, fx = item.fx, bag = w }, seen)
					prev = p
					if got[1] then
						hit = got[1]
					end
				end, function()
					if hit and hit.alive then
						-- fuoricampo: su in cielo e stellina
						G.knock(hit, dir * 35 + UP * 120)
						S.fx("hit", { pos = G.pos(hit), c = STAR })
						local sky = G.pos(hit) + dir * 10 + UP * 35
						S.fly(ball, ball.Position, sky, 0.8, 0, function()
							S.remove(ball)
							local star = S.part({ size = Vector3.new(2, 2, 2), shape = "Ball", color = STAR, neon = true, life = 1.5 })
							star.CFrame = CFrame.new(sky)
							S.spin(star, 2, 1)
							S.fade(star, 1.4)
							S.show("sparkle", sky, { c = STAR, n = 8 })
							S.say(sky, "DING!", STAR, 1.2)
						end)
						if u.alive then
							S.show("label", G.pos(u) + UP * 6, { tx = "FUORICAMPO!", c = STAR })
						end
					else
						S.fly(ball, ball.Position, S.ground(ball.Position + dir * 4) + UP * 0.35, 0.5, 1, function()
							S.fade(ball, 0.5)
						end)
						if u.alive then
							S.say(u.model, "MANCATA... UFFA!", Color3.fromRGB(200, 200, 200), 0.8)
						end
					end
				end)
			end },
		})
		return true
	end

	return {
		route = "weapon",
		replaceUse = function(ps, item, w)
			if not w or (w.n or 1) % 4 ~= 1 then
				return false
			end
			return homeRun(ps, item, w)
		end,
	}
end
