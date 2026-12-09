-- CALCIATORE (stella C, arma): i tiri normali restano. Ogni quarto tiro la ROVESCIATA: palleggi il
-- pallone sopra la testa e fai un balzo all'indietro, mentre sulla corsia davanti si accendono tre
-- cerchi (l'avviso). Poi il calcio: il pallone parte come una cannonata con una scia di fuoco, travolge
-- chi e' sulla corsia e in fondo scoppia contro il terreno. Per esultare scivoli in ginocchio sull'erba
-- (due strisce verdi restano a terra) fra i coriandoli: "CHE BOTTA!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local FIRE = Color3.fromRGB(255, 150, 40)
	local GRASS = Color3.fromRGB(70, 170, 60)

	local function rovesciata(ps, item, w)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return false
		end
		local k = S.mul(item)
		local size = math.clamp(item.size or 1, 0.6, 2.5)
		local c = G.fxColor(item.fx, FIRE)
		local dir = S.dir(u, ps.aim)
		local range = 34
		S.say(u.model, "ROVESCIATA!", Color3.new(1, 1, 1), 0.8)
		-- il pallone sale sopra la testa
		local ball = S.prop("ball", "soccer", { item.colors[1], item.colors[2] }, 1.6 * size)
		S.remove(ball, 3)
		local foot = S.ground(G.pos(u) + dir * 1.5) + UP * 0.6
		local top = G.pos(u) + UP * 4.5
		S.fly(ball, foot, top, 0.5, 2, nil, 2)
		G.motion(u, "impulse", UP * 32 - dir * 10)
		S.show("smoke", u, { c = Color3.fromRGB(220, 220, 220), n = 4 })
		-- avviso: tre cerchi sulla corsia
		local start = G.pos(u)
		for i = 1, 3 do
			S.warn(S.ground(start + dir * (range * i / 3)), 3.5 * size, 0.65, c)
		end
		S.fx("line", { from = start + UP, to = start + dir * range + UP, c = c, w = 0.15 })
		S.seq({
			{ 0.65, function()
				if not (u.alive and ball.Parent) then
					return
				end
				S.say(top, "BOOM!", c, 0.6)
				S.fx("muzzle", { pos = top, c = c })
				local from = S.cf(ball).Position
				local to = S.ground(start + dir * range) + UP * 1
				local prev = from
				local seen = {}
				S.anim(0.35, function(a)
					if not (u.alive and ball.Parent) then
						return
					end
					local p = from:Lerp(to, a)
					S.place(ball, CFrame.new(p) * CFrame.Angles(a * 20, 0, 0))
					S.sweep(u, prev, p, 2.5 * size, 12 * k, { knock = 90, fx = item.fx, bag = w }, seen)
					if math.random() < 0.6 then
						S.part({ shape = "Ball", size = Vector3.new(1.4, 1.4, 1.4) * size, cf = CFrame.new(p), color = c, neon = true, transp = 0.4, life = 0.25 })
					end
					prev = p
				end, function()
					if not u.alive then
						return
					end
					S.boom(u, to, 4 * size, 6 * k, { knock = 50, fx = item.fx, c = c, bag = w })
					S.show("label", to + UP * 4, { tx = "CANNONATA!", c = c })
					if ball.Parent then
						S.fade(ball, 0.4)
					end
				end)
			end },
			-- l'esultanza: scivolata in ginocchio
			{ 1.3, function()
				if not (u.alive and u.root) then
					return
				end
				local p0 = S.ground(G.pos(u))
				G.motion(u, "dash", dir * 55, 0.4)
				S.say(u.model, "CHE BOTTA!", Color3.fromRGB(255, 240, 90), 1)
				S.show("confetti", u, { c = item.colors[1], c2 = item.colors[2] })
				local sd = Vector3.new(-dir.Z, 0, dir.X)
				for j = -1, 1, 2 do
					local a = p0 + sd * 0.6 * j
					local b = a + dir * 9
					local strip = S.part({ size = Vector3.new(0.5, 0.08, 9), cf = CFrame.lookAt((a + b) / 2 + UP * 0.05, b + UP * 0.05), color = GRASS, life = 3 })
					S.seq({ { 1.5, function()
						if strip.Parent then
							S.fade(strip, 1)
						end
					end } })
				end
			end },
		})
		return true
	end

	return {
		route = "weapon",
		replaceUse = function(ps, item, w)
			if not w or (w.n or 1) % 4 ~= 0 then
				return false
			end
			return rovesciata(ps, item, w)
		end,
	}
end
