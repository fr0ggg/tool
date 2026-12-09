-- SPAM (stella F, arma): le letterine a raffica restano. Al primo colpo e poi ogni cinque, attorno al
-- nemico si aprono una dopo l'altra cinque finestrelle pubblicitarie ("HAI VINTO!", "CLICCA QUI!",
-- "OFFERTA!"...) con la barra blu e la crocetta rossa, mentre un cerchio giallo segna il posto (l'avviso).
-- Poi "INOLTRA A TUTTI!": le finestre si piegano in buste e gli piombano addosso una dopo l'altra,
-- lasciandolo confuso.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local PAPER = Color3.fromRGB(250, 250, 245)
	local BAR = Color3.fromRGB(60, 110, 230)
	local RED = Color3.fromRGB(230, 50, 50)
	local ADS = { "HAI VINTO!", "CLICCA QUI!", "OFFERTA!", "URGENTE!!", "RE: RE: RE:" }

	local function inbox(ps, item, w)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local e = G.nearestEnemy(u.team, S.aim(u, ps.aim, 60), 20) or S.enemy(u, 50)
		if not e then
			return
		end
		local k = S.mul(item)
		local c = G.fxColor(item.fx, item.colors[1] or Color3.fromRGB(250, 210, 60))
		local lock = S.ground(G.pos(e))
		S.warn(lock, 4, 0.9, c)
		local wins = {}
		for i = 1, 5 do
			S.seq({ { (i - 1) * 0.1, function()
				if not u.alive then
					return
				end
				local a = i * math.pi * 2 / 5 + math.random() * 0.4
				local p = lock + Vector3.new(math.cos(a), 0, math.sin(a)) * 4 + UP * (3 + (i % 3))
				local cf = CFrame.lookAt(p, lock + UP * 3)
				local win = {
					panel = S.part({ size = Vector3.new(2.6, 1.7, 0.1), cf = cf, color = PAPER, life = 1.6 }),
					bar = S.part({ size = Vector3.new(2.6, 0.35, 0.14), cf = cf * CFrame.new(0, 0.95, 0), color = BAR, neon = true, life = 1.6 }),
					x = S.part({ size = Vector3.new(0.3, 0.3, 0.18), cf = cf * CFrame.new(1.1, 0.95, 0), color = RED, neon = true, life = 1.6 }),
					pos = p,
				}
				wins[i] = win
				S.say(win.panel, ADS[i], BAR, 0.9)
				S.show("label", p + UP * 0.5, { tx = "pling!", c = c, size = 0.3 })
			end } })
		end
		S.seq({ { 0.9, function()
			if not u.alive then
				return
			end
			S.show("label", lock + UP * 7, { tx = "INOLTRA A TUTTI!", c = c })
			for i = 1, 5 do
				G.after((i - 1) * 0.07, function()
					local win = wins[i]
					if not (win and win.panel.Parent and u.alive) then
						return
					end
					S.remove(win.bar)
					S.remove(win.x)
					local env = win.panel
					env.Size = Vector3.new(1.2, 0.8, 0.1)
					S.fly(env, win.pos, lock + UP * 2, 0.25, 1.5, function()
						S.remove(env)
						S.fx("pop", { pos = lock + UP * 2, r = 1.5, c = PAPER })
						local _, list = S.hit(u, lock, 3.5, 2 * k, { knock = 6, fx = item.fx, bag = w })
						if i == 5 then
							for j = 1, #list do
								S.status(list[j].u, "confuse", 1.5, 1, u)
								S.show("glyphs", list[j].u, { tx = "@!?", c = BAR, n = 6, mode = "swirl", dur = 1.2 })
							end
						end
					end, 2)
				end, "spam busta")
			end
		end } })
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 5 ~= 1 then
				return
			end
			inbox(ps, item, w)
		end,
	}
end
