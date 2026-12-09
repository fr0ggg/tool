-- POLI MAGNETICI (stella O, force): la spinta dei poli uguali che fa volare via resta. Al primo uso e poi
-- ogni tre attorno al nemico salgono tre ANELLI MAGNETICI rossi, uno sopra l'altro, che galleggiano e
-- molleggiano senza toccarsi (stessi poli: si respingono!), come l'esperimento con le calamite ad anello
-- infilate su una matita: qui la matita e' lui (il cerchio e' l'avviso). "GIRO QUELLO IN MEZZO!": l'anello
-- centrale si capovolge e diventa blu, e "CLAC-CLAC-CLAC!" si schiacciano tutti insieme su di lui. Poi si
-- rigira rosso, e i tre anelli si respingono di colpo: "BOING!", e lui vola in alto.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local NS = 6
	local R = 2.6

	local function rings(ps, item, w)
		local u = ps.unit
		local e = u and u.alive and S.enemy(u, 45)
		if not e then
			return
		end
		w.poleT = G.now() + 3
		local k = S.mul(item)
		local bag = { item = item }
		local cN = item.colors[1] or Color3.fromRGB(230, 50, 50)
		local cS = item.colors[2] or Color3.fromRGB(50, 110, 240)
		local c = G.fxColor(item.fx, Color3.fromRGB(255, 240, 120))
		local P = S.ground(G.pos(e))
		local L = 3
		local ring = {}
		for j = 1, 3 do
			ring[j] = { seg = {}, h = 0, tilt = 0, r = R }
			for i = 1, NS do
				ring[j].seg[i] = S.part({ size = Vector3.new(2.8, 0.7, 0.9), color = cN, mat = "Metal", life = L })
			end
		end
		local st = { bob = 1, spin = 0 }
		S.loop(function(dt, t)
			if not ring[1].seg[1].Parent then
				return false
			end
			st.spin = st.spin + dt * 1.5
			for j = 1, 3 do
				local rg = ring[j]
				local y = rg.h + math.sin(t * 7 + j * 2) * 0.35 * st.bob
				local base = CFrame.new(P + UP * y) * CFrame.Angles(rg.tilt, 0, 0) * CFrame.Angles(0, st.spin * ((j % 2 == 0) and -1 or 1), 0)
				for i = 1, NS do
					rg.seg[i].CFrame = base * CFrame.Angles(0, i * math.pi * 2 / NS, 0) * CFrame.new(0, 0, -rg.r)
				end
			end
			return u.alive
		end, L)
		local high = { 1.2, 3.6, 6 }
		S.anim(0.4, function(a)
			for j = 1, 3 do
				ring[j].h = high[j] * S.ease.back(a)
			end
		end)
		S.say(P + UP * 9, "STESSI POLI: SI RESPINGONO!", cN, 0.8)
		S.warn(P, 3.2, 1.0, c)
		local function paint(j, col)
			for i = 1, NS do
				ring[j].seg[i].Color = col
			end
		end
		S.seq({
			{ 0.85, function()
				S.say(P + UP * 9, "GIRO QUELLO IN MEZZO!", cS, 0.6)
				S.anim(0.3, function(a)
					ring[2].tilt = math.pi * a
				end, function()
					ring[2].tilt = 0
					paint(2, cS)
				end)
			end },
			{ 1.2, function()
				st.bob = 0
				local h0 = { ring[1].h, ring[2].h, ring[3].h }
				local low = { 0.4, 1.1, 1.8 }
				S.anim(0.2, function(a)
					for j = 1, 3 do
						ring[j].h = h0[j] + (low[j] - h0[j]) * a * a
					end
				end)
			end },
			{ 1.4, function()
				if not u.alive then
					return
				end
				S.show("label", P + UP * 6, { tx = "CLAC-CLAC-CLAC!", c = cS, size = 1.1 })
				S.fx("thud", { pos = P, r = 3 })
				S.hit(u, P, 3.2, 7 * k, { knock = 0, stun = 0.8, fx = item.fx, bag = bag })
			end },
			{ 1.8, function()
				S.say(P + UP * 7, "E ORA... RIGIRO!", cN, 0.6)
				S.warn(P, 3.6, 0.6, cN)
				S.anim(0.3, function(a)
					ring[2].tilt = math.pi * a
				end, function()
					ring[2].tilt = 0
					paint(2, cN)
				end)
			end },
			{ 2.4, function()
				local h0 = { ring[1].h, ring[2].h, ring[3].h }
				local top = { 3, 8, 13 }
				S.anim(0.45, function(a)
					for j = 1, 3 do
						ring[j].h = h0[j] + (top[j] - h0[j]) * S.ease.out(a)
						ring[j].r = R + 2.5 * a * j
					end
				end)
				if not u.alive then
					return
				end
				S.show("label", P + UP * 8, { tx = "BOING!", c = cN, size = 1.3 })
				S.show("ring", P + UP, { c = c, r = 4 })
				S.hit(u, P, 3.6, 6 * k, { knock = 8, up = 30, fx = item.fx, bag = bag })
			end },
			{ 2.6, function()
				for j = 1, 3 do
					for i = 1, NS do
						S.fade(ring[j].seg[i], 0.35)
					end
				end
			end },
		})
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 3 ~= 1 or G.now() < (w.poleT or 0) then
				return
			end
			rings(ps, item, w)
		end,
	}
end
