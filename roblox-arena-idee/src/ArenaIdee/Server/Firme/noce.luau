-- NOCE (stella J, throw): i lanci che rimbalzano quattro volte restano. Al primo lancio e poi ogni quarto
-- sopra di te compare una noce gigante che si apre come una scatola: dentro il gheriglio sembra un
-- CERVELLO che pensa ("HMM...", tra numeri e segni che girano). A terra si accendono tre cerchi: i
-- rimbalzi calcolati. La noce si richiude "CLAC!" e fa il tiro perfetto "TOC! TOC!" fino all'ultimo
-- cerchio, sulla testa del nemico: "CALCOLATO!", e lui resta a vedere le stelle.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local SHELL = Color3.fromRGB(150, 105, 60)
	local KERNEL = Color3.fromRGB(225, 195, 150)
	local THINK = Color3.fromRGB(255, 240, 150)

	local function trick(ps, item, w)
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
		local cS = item.colors[1] or SHELL
		local c = G.fxColor(item.fx, THINK)
		local R = 1.3 * sz
		local H0 = G.pos(u) + UP * 6
		-- due gusci e il gheriglio-cervello
		local top = S.part({ shape = "Ball", size = Vector3.new(2 * R, R, 2 * R), color = cS, mat = "Wood", life = 3.2, cf = CFrame.new(H0 + UP * 0.3) })
		local bot = S.part({ shape = "Ball", size = Vector3.new(2 * R, R, 2 * R), color = cS, mat = "Wood", life = 3.2, cf = CFrame.new(H0 - UP * 0.3) })
		local brain = S.part({ shape = "Ball", size = Vector3.new(1.6 * R, 1.3 * R, 1.8 * R), color = KERNEL, mat = "Cobblestone", life = 3.2, cf = CFrame.new(H0) })
		local st = { pos = H0, open = 0, spin = 0 }
		S.loop(function(dt, t)
			if not top.Parent then
				return false
			end
			local cf = CFrame.new(st.pos) * CFrame.Angles(st.spin, 0, 0)
			top.CFrame = cf * CFrame.new(0, 0.3 + st.open * 1.2, 0) * CFrame.Angles(0, 0, st.open * 0.5)
			bot.CFrame = cf * CFrame.new(0, -0.3 - st.open * 0.3, 0)
			brain.CFrame = cf
			return true
		end, 3.2)
		S.anim(0.25, function(a)
			st.open = S.ease.back(a)
		end)
		S.say(brain, "HMM...", THINK, 0.8)
		S.show("glyphs", H0 + UP * 2, { tx = "+-x=", c = THINK, n = 6, mode = "spin" })
		-- i rimbalzi calcolati (presi quando si accendono i cerchi)
		local pts
		S.seq({
			{ 0.45, function()
				if not (u.alive and e.alive) then
					return
				end
				local P = S.ground(G.pos(e))
				local d = G.flatDir(G.pos(u), P)
				if d.Magnitude < 0.1 then
					d = S.dir(u, ps.aim)
				end
				local side = Vector3.new(-d.Z, 0, d.X)
				pts = { S.ground(P + side * 5 - d * 3), S.ground(P - side * 5 - d * 1), P }
				S.warn(pts[1], 2.4, 0.65, c)
				S.warn(pts[2], 2.4, 1, c)
				S.warn(pts[3], 3, 1.4, c)
				S.fx("line", { from = pts[1] + UP * 0.2, to = pts[2] + UP * 0.2, c = c, w = 0.3 })
				S.fx("line", { from = pts[2] + UP * 0.2, to = pts[3] + UP * 0.2, c = c, w = 0.3 })
			end },
			{ 0.8, function()
				st.open = 0
				S.show("label", st.pos + UP * 2, { tx = "CLAC!", c = cS, size = 0.8 })
			end },
		})
		local function hop(i, t0)
			G.after(t0, function()
				if not (pts and u.alive and top.Parent) then
					return
				end
				local from = st.pos
				local to = pts[i] + UP * R
				local arc = (i == 3) and 7 or 4
				local dur = (i == 3) and 0.4 or 0.3
				S.anim(dur, function(a)
					st.pos = from:Lerp(to, a) + UP * (arc * 4 * a * (1 - a))
					st.spin = st.spin + 0.4
				end, function()
					if not u.alive then
						return
					end
					if i < 3 then
						S.show("label", to + UP * 3, { tx = "TOC!", c = cS, size = 0.8 })
						S.fx("thud", { pos = pts[i], r = 2 })
						S.hit(u, pts[i], 2.4, 3 * k, { knock = 8, fx = item.fx, bag = w })
					else
						S.show("label", to + UP * 5, { tx = "CALCOLATO!", c = THINK, size = 1.3 })
						S.show("glyphs", to + UP * 3, { tx = "*", c = THINK, n = 5, mode = "spin" })
						S.fx("pulse", { pos = to, r = 3.5, c = c })
						S.hit(u, pts[3], 3, 9 * k, { knock = 14, up = 10, stun = 0.9, fx = item.fx, bag = w })
						-- rotola via soddisfatta
						local away = S.ground(to + G.flatDir(pts[2], pts[3]) * 6) + UP * R
						S.anim(0.5, function(b)
							st.pos = to:Lerp(away, S.ease.out(b))
							st.spin = st.spin + 0.3
						end)
						G.after(0.5, function()
							S.fade(top, 0.3)
							S.fade(bot, 0.3)
							S.fade(brain, 0.3)
						end, "noce via")
					end
				end)
			end, "noce rimbalzo")
		end
		hop(1, 0.8)
		hop(2, 1.1)
		hop(3, 1.4)
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 4 ~= 1 or G.now() - (w.noceT or -10) < 3 then
				return
			end
			w.noceT = G.now()
			trick(ps, item, w)
		end,
	}
end
