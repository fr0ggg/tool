-- VOCE DA ELIO (stella O, beam): la vocina stridula che confonde resta. Al primo colpo e poi ogni quarto
-- dici "CIAO!" con la voce da palloncino, ma le parole sono cosi' leggere che volano via: quattro
-- PALLONCINI, uno per lettera, "C", "I", "A", "O", vanno a legarsi al nemico (il cerchio e' l'avviso) e
-- lo tirano su, "SU, SU, SU!". Poi scoppiano uno alla volta, "POP! POP! POP!", e all'ultimo lui ricade
-- giu' a terra: "PLOF!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local PINK = Color3.fromRGB(255, 150, 200)
	local LILAC = Color3.fromRGB(190, 150, 240)
	local STRING = Color3.fromRGB(240, 240, 240)
	local WORD = { "C", "I", "A", "O" }

	local function squeak(ps, item, w)
		local u = ps.unit
		local e = u and u.alive and u.root and S.enemy(u, 45)
		if not e then
			return
		end
		w.heliumT = G.now() + 3.2
		local k = S.mul(item)
		local bag = { item = item }
		local c1 = item.colors[1] or PINK
		local c2 = item.colors[2] or LILAC
		local c = G.fxColor(item.fx, c2)
		local P = S.ground(G.pos(e))
		local L = 3.2
		local balls, strings = {}, {}
		for i = 1, 4 do
			balls[i] = S.part({ shape = "Ball", size = Vector3.new(1.6, 1.9, 1.6), color = (i % 2 == 1) and c1 or c2, life = L })
			strings[i] = S.part({ size = Vector3.new(0.06, 0.06, 1), color = STRING, transp = 1, life = L })
		end
		local mouth = (u.root.CFrame * CFrame.new(0, 1.3, -1)).Position
		local st = { pos = {}, tied = false, anchor = P + UP * 1.5, tgt = nil, popped = {} }
		for i = 1, 4 do
			st.pos[i] = mouth
		end
		S.loop(function(dt, t)
			if not balls[1].Parent then
				return false
			end
			if st.tgt and st.tgt.alive then
				st.anchor = G.pos(st.tgt) + UP * 1.5
			end
			for i = 1, 4 do
				if not st.popped[i] then
					local q = st.pos[i] + Vector3.new(math.sin(t * 2 + i) * 0.3, math.sin(t * 3 + i) * 0.25, 0)
					balls[i].CFrame = CFrame.new(q)
					if st.tied then
						local bot = q - UP * 0.95
						local len = (bot - st.anchor).Magnitude
						strings[i].Size = Vector3.new(0.06, 0.06, math.max(0.1, len))
						strings[i].CFrame = CFrame.lookAt((bot + st.anchor) / 2, st.anchor)
					end
				end
			end
			return true
		end, L)
		S.show("label", G.pos(u) + UP * 4.5, { tx = "FSSS... CIAO!", c = c1, size = 0.8 })
		-- le lettere-palloncino escono una alla volta e salgono verso il nemico
		local d = G.flatDir(G.pos(u), P)
		local side = Vector3.new(-d.Z, 0, d.X)
		for i = 1, 4 do
			local goal = P + side * ((i - 2.5) * 1.6) + UP * 6
			S.seq({ { (i - 1) * 0.12, function()
				S.say(balls[i], WORD[i], (i % 2 == 1) and c1 or c2, 1.1)
				S.anim(0.9, function(a)
					st.pos[i] = mouth:Lerp(goal, S.ease.inOut(a)) + UP * math.sin(a * math.pi) * 2
				end)
			end } })
		end
		S.seq({
			{ 0.5, function()
				if u.alive then
					S.warn(P, 4, 1.0, c)
				end
			end },
			{ 1.5, function()
				if not u.alive then
					return
				end
				st.tied = true
				for i = 1, 4 do
					strings[i].Transparency = 0
				end
				S.say(P + UP * 9, "SU, SU, SU!", c1, 0.8)
				local n, list = S.hit(u, P, 4, 4 * k, { knock = 0, up = 16, fx = item.fx, bag = bag })
				if n > 0 then
					st.tgt = list[1].u
					S.status(st.tgt, "confuse", 1.5)
				end
				local from = {}
				for i = 1, 4 do
					from[i] = st.pos[i]
				end
				S.anim(0.6, function(a)
					for i = 1, 4 do
						st.pos[i] = from[i] + UP * 4 * a
					end
				end)
			end },
		})
		-- scoppiano uno alla volta
		for i = 1, 4 do
			S.seq({ { 2.1 + (i - 1) * 0.15, function()
				st.popped[i] = true
				S.show("label", balls[i].Position + UP * 1.5, { tx = "POP!", c = (i % 2 == 1) and c1 or c2, size = 0.8 })
				S.show("confetti", balls[i].Position, { c = c1, c2 = c2, n = 6, r = 1.5 })
				S.remove(balls[i])
				S.remove(strings[i])
			end } })
		end
		S.seq({
			{ 2.0, function()
				if u.alive then
					st.land = S.ground(st.anchor)
					S.warn(st.land, 4, 0.7, c)
				end
			end },
			{ 2.7, function()
				if not (u.alive and st.land) then
					return
				end
				local Q = st.land
				S.show("label", Q + UP * 5, { tx = "PLOF!", c = c2, size = 1.2 })
				S.fx("thud", { pos = Q, r = 4 })
				S.hit(u, Q, 4, 7 * k, { knock = 8, stun = 0.5, fx = item.fx, bag = bag })
			end },
		})
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 4 ~= 1 or G.now() < (w.heliumT or 0) then
				return
			end
			G.after(0.1, function()
				squeak(ps, item, w)
			end, "voce_da_elio")
		end,
	}
end
