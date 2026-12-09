-- TEIERA (stella H, shoot): il te' bollente vola a parabola come sempre. Al primo tiro e poi ogni quinto,
-- una bustina da te' gigante cala appesa al suo filo sopra il nemico, mentre a terra si allarga una pozza
-- ambrata (l'avviso). Poi "TUFFO! TUFFO! TUFFO!": la bustina lo inzuppa tre volte su e giu', e a ogni
-- tuffo schizza te' caldo. Alla fine viene strizzata ("STRIZZ!") e lanciata via con uno schizzo che spinge.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local TEA = Color3.fromRGB(190, 110, 40)
	local PAPER = Color3.fromRGB(235, 220, 185)

	local function teabag(ps, item, w)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local e = S.enemy(u, 45)
		if not e then
			return
		end
		local k = S.mul(item)
		local sz = math.clamp(item.size or 1, 0.8, 1.4)
		local c = G.fxColor(item.fx, TEA)
		local tag = item.colors[2] or Color3.fromRGB(60, 90, 200)
		local P = S.ground(G.pos(e))
		local R = 3.2 * sz
		local pool = S.part({ shape = "Cylinder", size = Vector3.new(0.15, 0.5, 0.5), cf = CFrame.new(P + UP * 0.08) * CFrame.Angles(0, 0, math.pi / 2), color = c, mat = "Glass", transp = 0.25, life = 3 })
		S.anim(0.35, function(a)
			if pool.Parent then
				pool.Size = Vector3.new(0.15, 0.5 + R * 2.6 * a, 0.5 + R * 2.6 * a)
			end
		end)
		local bagp = S.part({ size = Vector3.new(2.6, 3.2, 0.8) * sz, color = PAPER, mat = "Fabric", life = 3 })
		local thread = S.part({ size = Vector3.new(0.08, 1, 0.08), color = Color3.new(1, 1, 1), life = 3 })
		local label = S.part({ size = Vector3.new(1.2, 1.2, 0.1), color = tag, life = 3 })
		local st = { y = 20, twist = 0, free = false }
		S.loop(function(dt, t)
			if not bagp.Parent then
				return false
			end
			if not st.free then
				local p = P + UP * (st.y + 1.6 * sz)
				bagp.CFrame = CFrame.new(p) * CFrame.Angles(0, t * 1.2 + st.twist, math.sin(t * 3) * 0.08)
				local top = p + UP * 1.6 * sz
				local len = 9
				thread.Size = Vector3.new(0.08, len, 0.08)
				thread.CFrame = CFrame.new(top + UP * len / 2)
				label.CFrame = CFrame.new(top + UP * (len + 0.6)) * CFrame.Angles(0, t * 1.2, 0)
			end
			return true
		end, 3)
		S.anim(0.5, function(a)
			st.y = 20 - 13.5 * S.ease.out(a)
		end)
		S.warn(P, R, 2, c)
		S.say(label, "L'ORA DEL TE'!", tag, 0.8)
		for n = 1, 3 do
			S.seq({ { 0.4 + n * 0.45, function()
				S.anim(0.12, function(a)
					st.y = 6.5 - 6.3 * a
				end, function()
					if u.alive then
						S.show("label", P + UP * 6, { tx = "TUFFO!", c = c, size = 0.8 + n * 0.15 })
						S.show("props", P + UP * 0.5, { mode = "ball", c = c, n = 8, size = 0.35 })
						S.hit(u, P, R, 4 * k, { knock = 0, fx = item.fx, bag = w })
					end
					S.anim(0.2, function(a)
						st.y = 0.2 + 6.3 * a
					end)
				end)
			end } })
		end
		S.seq({
			{ 1.75, function()
				S.warn(P, R + 1.5, 0.6, c)
				S.say(bagp, "STRIZZ!", PAPER, 0.6)
				S.anim(0.4, function(a)
					st.twist = a * 12
				end)
				S.show("glyphs", P + UP * 7, { tx = "...", c = c, n = 5 })
			end },
			{ 2.35, function()
				st.free = true
				local p0 = bagp.Position
				local away = P + Vector3.new(6, 2, -5)
				S.fly(bagp, p0, away, 0.45, 6, nil, 2)
				S.fade(bagp, 0.5)
				S.fade(thread, 0.2)
				S.fade(label, 0.4)
				S.fade(pool, 0.6)
				if not u.alive then
					return
				end
				S.fx("geyser", { c = c, pos = P, r = R })
				S.hit(u, P, R + 1.5, 5 * k, { knock = 26, up = 10, fx = item.fx, bag = w })
			end },
		})
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 5 ~= 1 then
				return
			end
			teabag(ps, item, w)
		end,
	}
end
