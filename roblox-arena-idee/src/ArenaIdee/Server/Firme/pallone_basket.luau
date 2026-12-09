-- PALLONE DA BASKET (stella C, arma da lancio): i lanci normali (che rimbalzano) restano. Ogni quarto
-- lancio fai tre palleggi ("TUM! TUM! TUM!") e sopra la testa del nemico compare un CANESTRO che lo
-- segue come un'aureola dispettosa. Quando il canestro si ferma (cerchio arancione per terra) il pallone
-- parte con un tiro altissimo, entra nel canestro ("CIUF!") e gli piomba in testa: "SCHIACCIATA!", +3.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local ORANGE = Color3.fromRGB(255, 130, 30)
	local WHITE = Color3.fromRGB(250, 250, 250)

	local function dunk(ps, item, w)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return false
		end
		local tg = S.enemy(u, 45)
		if not tg then
			return false
		end
		local k = S.mul(item)
		local size = math.clamp(item.size or 1, 0.7, 2.5)
		local c = G.fxColor(item.fx, ORANGE)
		local bag = w
		-- 1) tre palleggi davanti a te
		local ball = S.model(item, { height = 1.2 * size })
		local function foot()
			return S.ground(G.pos(u) + S.dir(u, ps.aim) * 2) + UP * 0.6
		end
		S.place(ball, CFrame.new(foot()))
		for i = 1, 3 do
			S.seq({
				{ (i - 1) * 0.3, function()
					if ball.Parent and u.alive then
						local f = foot()
						S.fly(ball, f, f, 0.28, 2.5, nil, 1)
						S.say(f + UP * 2.5, "TUM!", ORANGE, 0.3)
					end
				end },
			})
		end
		-- 2) il canestro compare sopra il nemico e lo segue
		local hoop = S.prop("sports", "hoop", { ORANGE, WHITE, Color3.fromRGB(200, 40, 40) }, 3 * size)
		local hoopH = 7 * size
		local frozen = nil
		S.show("spot", tg, { c = c })
		S.say(u.model, "CANESTRO!", ORANGE, 0.8)
		local apex = nil
		S.loop(function(dt, t)
			if not (hoop.Parent and u.alive) then
				return false
			end
			if not frozen then
				if t > 1.2 or not tg.alive then
					-- il canestro si ferma: da qui almeno 0,5 s prima della schiacciata
					frozen = S.ground(tg.alive and G.pos(tg) or G.pos(u) + S.dir(u) * 10)
					S.warn(frozen, 4 * size, 0.6, c)
					S.say(frozen + UP * 3, "OCCHIO!", c, 0.6)
				else
					S.place(hoop, S.face(S.ground(G.pos(tg)) + UP * hoopH + Vector3.new(0, math.sin(t * 8) * 0.3, 0), G.flatDir(G.pos(tg), G.pos(u))))
				end
			end
			return t < 2.6
		end, 2.7)
		-- 3) tiro altissimo: il pallone sale sopra il canestro mentre ancora ti segue
		S.seq({
			{ 0.8, function()
				if not (ball.Parent and u.alive and tg.alive) then
					return
				end
				apex = S.ground(G.pos(tg)) + UP * (hoopH + 6)
				S.say(u.model, "TIRO DA TRE!", ORANGE, 0.6)
				S.fly(ball, foot() + UP, apex, 0.45, 4, nil, 2)
			end },
			-- 4) giu' dentro il canestro fermo e in testa
			{ 1.3, function()
				if not (ball.Parent and u.alive and frozen and apex) then
					S.remove(ball)
					return
				end
				local top = frozen + UP * (hoopH + 0.5)
				S.fly(ball, apex, top, 0.3, 0, function()
					if not ball.Parent then
						return
					end
					S.say(top + UP * 2, "CIUF!", WHITE, 0.5)
					S.show("sparkle", top, { c = c, n = 8 })
					S.fly(ball, top, frozen + UP * 1, 0.15, 0, function()
						if u.alive then
							local n = S.hit(u, frozen + UP * 1.5, 4 * size, 12 * k, { fx = item.fx, knock = 35, stun = 0.6, bag = bag })
							S.fx("thud", { pos = frozen, r = 3 })
							S.show("label", frozen + UP * 5, { tx = (n > 0) and "SCHIACCIATA!" or "CANESTRO!", c = c })
							S.show("glyphs", frozen + UP * 3, { tx = "+3", c = ORANGE, mode = "rise", n = 4 })
							S.show("confetti", frozen + UP * hoopH, { c = ORANGE, c2 = WHITE, n = 14 })
						end
						-- rimbalza via e sparisce
						local away = S.ground(frozen + S.dir(u) * 5)
						S.fly(ball, frozen + UP * 1, away + UP * 0.6, 0.5, 3, function()
							S.fade(ball, 0.4)
						end, 1)
						if hoop.Parent then
							S.spin(hoop, 1, 0.5)
							S.fade(hoop, 0.6)
						end
					end, 1)
				end, 1)
			end },
			{ 3, function()
				S.remove(hoop)
				S.remove(ball)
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
			return dunk(ps, item, w)
		end,
	}
end
