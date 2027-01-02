-- LAVAGNA (stella J, aura): lo stridio delle unghie sulla lavagna resta. In piu' dietro al nemico si alza
-- una lavagna girevole sul suo cavalletto: "ALLA LAVAGNA!" (il cerchio e' l'avviso) e lui resta li'
-- impalato come all'interrogazione. Due cancellini giganti arrivano dai lati e gli battono addosso per
-- spolverarsi, "PAF! PAF! PAF!", in nuvolette di gesso. Poi la lavagna fa un giro completo sul perno,
-- "GIRA!", e lo spazza via.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local SLATE = Color3.fromRGB(30, 70, 50)
	local WOOD = Color3.fromRGB(150, 100, 60)
	local FELT = Color3.fromRGB(60, 60, 70)
	local CHALK = Color3.fromRGB(245, 245, 240)

	local function quiz(ps, item)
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
		local cS = item.colors[1] or SLATE
		local cW = item.colors[2] or WOOD
		local c = G.fxColor(item.fx, Color3.fromRGB(255, 230, 90))
		local P = S.ground(G.pos(e))
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.1 then
			d = Vector3.new(0, 0, -1)
		end
		local side = Vector3.new(-d.Z, 0, d.X)
		local L = 3.4
		local base = S.face(P + d * 2, d)
		local legL = S.part({ size = Vector3.new(0.5, 7, 0.5), color = cW, mat = "Wood", life = L })
		local legR = S.part({ size = Vector3.new(0.5, 7, 0.5), color = cW, mat = "Wood", life = L })
		local board = S.part({ size = Vector3.new(7, 5, 0.4), color = cS, mat = "Slate", life = L })
		local rim = S.part({ size = Vector3.new(7.6, 5.6, 0.3), color = cW, mat = "Wood", life = L })
		local erasers = {}
		for s = -1, 1, 2 do
			erasers[#erasers + 1] = {
				s = s,
				felt = S.part({ size = Vector3.new(1, 2.4, 3.4), color = FELT, mat = "Fabric", life = L }),
				top = S.part({ size = Vector3.new(1, 2.4, 3.4), color = cW, mat = "Wood", life = L }),
			}
		end
		local st = { rise = 0, flip = 0, gap = 12, ey = 30 }
		S.loop(function(dt, t)
			if not board.Parent then
				return false
			end
			local cf = base * CFrame.new(0, -7 + 7 * st.rise, 0)
			legL.CFrame = cf * CFrame.new(-4, 3.5, 0)
			legR.CFrame = cf * CFrame.new(4, 3.5, 0)
			local pivot = cf * CFrame.new(0, 4.5, 0) * CFrame.Angles(st.flip, 0, 0)
			board.CFrame = pivot
			rim.CFrame = pivot * CFrame.new(0, 0, 0.1)
			for i = 1, #erasers do
				local er = erasers[i]
				local p = P + UP * (3 + st.ey) + side * er.s * st.gap
				local look = CFrame.lookAt(p, p - side * er.s)
				er.felt.CFrame = look * CFrame.new(0, 0, -0.5) * CFrame.Angles(0, math.pi / 2, 0)
				er.top.CFrame = look * CFrame.new(0, 0, 0.5) * CFrame.Angles(0, math.pi / 2, 0)
			end
			return t < L - 0.1
		end, L)
		S.anim(0.4, function(a)
			st.rise = S.ease.back(a)
		end)
		S.say(board, "ALLA LAVAGNA!", CHALK, 1)
		S.warn(P, 3.5, 0.9, c)
		S.anim(0.6, function(a)
			st.ey = 30 * (1 - a)
		end)
		S.seq({
			{ 0.9, function()
				if not u.alive then
					return
				end
				local _, list = S.hit(u, P, 3.5, 3 * k, { knock = 0, fx = item.fx, bag = bag })
				for j = 1, #(list or {}) do
					S.status(list[j].u, "glue", 1.5, 1, u)
				end
				S.show("label", P + UP * 6, { tx = "INTERROGATO!", c = c, size = 0.9 })
			end },
			{ 1.1, function()
				for i = 1, 3 do
					G.after((i - 1) * 0.3, function()
						S.anim(0.12, function(a)
							st.gap = 6 - 4.8 * a
						end, function()
							S.anim(0.14, function(a)
								st.gap = 1.2 + 4.8 * a
							end)
						end)
						G.after(0.12, function()
							if u.alive then
								S.show("label", P + UP * (5 + i), { tx = "PAF!", c = CHALK, size = 0.9 })
								S.show("smoke", P + UP * 3, { c = CHALK, n = 5 })
								S.hit(u, P, 2.5, 2.5 * k, { knock = 0, fx = item.fx, bag = bag })
							end
						end, "lavagna paf")
					end, "lavagna cancellini")
				end
			end },
			{ 1.0, function()
				S.anim(0.1, function(a)
					st.gap = 12 - 6 * a
				end)
			end },
			{ 1.9, function()
				S.warn(P, 4.5, 0.55, CHALK)
				S.anim(0.5, function(a)
					st.ey = 30 * a * a
				end)
			end },
			{ 2.45, function()
				S.anim(0.45, function(a)
					st.flip = a * math.pi * 2
				end)
				if not u.alive then
					return
				end
				S.show("label", P + UP * 8, { tx = "GIRA!", c = c, size = 1.3 })
				S.fx("pulse", { c = cS, pos = P + UP * 3, r = 4.5 })
				S.hit(u, P, 4.5, 8 * k, { knock = 40, up = 12, fx = item.fx, bag = bag })
			end },
			{ 2.95, function()
				local list = { legL, legR, board, rim }
				for i = 1, #list do
					S.fade(list[i], 0.3)
				end
				for i = 1, #erasers do
					S.fade(erasers[i].felt, 0.3)
					S.fade(erasers[i].top, 0.3)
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
			quiz(ps, item)
		end,
	}
end
