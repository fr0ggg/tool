-- STAMINA (stella T, buff): il secondo fiato che ti fa correre di piu' e riprendere resta, come sempre. In
-- piu' sopra il nemico compare la sua BARRA DELLA STAMINA, verde e piena: "ANF... ANF...". Si svuota una
-- tacca alla volta, lui rallenta col fiatone, e ogni tacca vola a ricaricare la TUA barra sopra di te.
-- Barra piena: "SECONDO FIATO!", la tua barra si gira verso di lui e si allunga come un'asta telescopica
-- (il cerchio e' l'avviso) fino a dargli una spintona: "TUTTA ENERGIA!". Poi torna corta e sparisce.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local GREEN = Color3.fromRGB(90, 220, 80)
	local YEL = Color3.fromRGB(250, 220, 60)
	local FRAME = Color3.fromRGB(40, 40, 55)
	local N, GAP, W = 4, 1.3, 5.6

	local function go(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local e = S.enemy(u, 50)
		if not e then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local cY = item.colors[1] or YEL
		local cG = item.colors[2] or GREEN
		local c = G.fxColor(item.fx, cG)
		local L = 3.5
		local fE = S.part({ size = Vector3.new(1.2, 1.2, W), color = FRAME, transp = 0.45, life = L })
		local fM = S.part({ size = Vector3.new(1.2, 1.2, W), color = FRAME, transp = 0.45, life = L })
		local seg, where, flyP = {}, {}, {}
		for j = 1, N do
			seg[j] = S.part({ size = Vector3.new(0.8, 0.8, 1.1), color = cG, neon = true, life = L })
			where[j] = 1
		end
		local st = { turn = 0, ext = 0, rd = nil, cE = G.pos(e), cM = G.pos(u), side = Vector3.new(1, 0, 0), ax = Vector3.new(1, 0, 0) }
		local function slot(cen, ax, j)
			return cen + ax * ((j - (N + 1) / 2) * GAP)
		end
		S.loop(function()
			if not fE.Parent then
				return false
			end
			local pm = G.pos(u)
			local pe = e.alive and G.pos(e) or (st.cE - UP * 7)
			local d = G.flatDir(pm, pe)
			if d.Magnitude < 0.1 then
				d = Vector3.new(0, 0, -1)
			end
			st.side = Vector3.new(-d.Z, 0, d.X)
			st.cE = pe + UP * 7
			st.cM = pm + UP * 6.5
			local ax = st.side
			if st.rd then
				ax = (st.side * (1 - st.turn) + st.rd * st.turn).Unit
			end
			st.ax = ax
			fE.CFrame = CFrame.lookAt(st.cE, st.cE + st.side)
			local mc = st.cM + ax * (st.ext / 2)
			fM.Size = Vector3.new(1.2, 1.2, W + st.ext)
			fM.CFrame = CFrame.lookAt(mc, mc + ax)
			for j = 1, N do
				local p
				if where[j] == 1 then
					p = slot(st.cE, st.side, j)
				elseif where[j] == 3 then
					p = slot(st.cM, ax, j) - ax * (st.ext / 2) * 0
				else
					p = flyP[j] or st.cE
				end
				seg[j].CFrame = CFrame.lookAt(p, p + ((where[j] == 3) and ax or st.side))
			end
			return S.alive(ps) ~= false and u.alive
		end, L)
		S.say(st.cE + UP * 1.5, "ANF... ANF...", cG, 0.9)
		S.status(e, "slow", 2.2)
		for i = 1, N do
			local j = N + 1 - i
			G.after(0.45 + (i - 1) * 0.35, function()
				if not u.alive then
					return
				end
				where[j] = 2
				S.fx("poof", { c = Color3.new(1, 1, 1), pos = G.pos(e) + UP * 2, r = 1.5 })
				S.anim(0.3, function(a)
					flyP[j] = slot(st.cE, st.side, j):Lerp(slot(st.cM, st.ax, i), a) + UP * 5 * a * (1 - a)
				end, function()
					where[j] = 3
				end)
			end, "stamina tacca")
		end
		local P
		S.seq({
			{ 1.95, function()
				if not (u.alive and e.alive) then
					return
				end
				P = S.ground(G.pos(e))
				st.rd = (P + UP * 2 - st.cM).Unit
				S.say(u.model, "SECONDO FIATO!", cY, 0.8)
				S.warn(P, 4.5, 0.65, c)
				for j = 1, N do
					seg[j].Color = cY
				end
				S.anim(0.3, function(a)
					st.turn = S.ease.out(a)
				end)
			end },
			{ 2.45, function()
				if not (P and u.alive) then
					return
				end
				local len = math.max(0, (P + UP * 2 - st.cM).Magnitude - W / 2)
				S.anim(0.15, function(a)
					st.ext = len * a * a
				end, function()
					if not u.alive then
						return
					end
					S.hit(u, P, 4.5, 10 * k, { knock = 40, up = 12, fx = item.fx, bag = bag })
					S.show("label", P + UP * 6, { tx = "TUTTA ENERGIA!", c = cY, size = 1.2 })
					S.shake(P, 2)
					S.anim(0.35, function(a)
						st.ext = len * (1 - a)
					end)
				end)
			end },
			{ 3.1, function()
				S.fade(fE, 0.3)
				S.fade(fM, 0.3)
				for j = 1, N do
					S.fade(seg[j], 0.3)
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
			G.after(0.2, function()
				go(ps, item)
			end, "stamina")
		end,
	}
end
