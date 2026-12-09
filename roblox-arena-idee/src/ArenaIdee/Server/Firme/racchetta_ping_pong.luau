-- RACCHETTA DA PING PONG (stella L, shoot): le palline velocissime restano. Al primo colpo e poi ogni
-- dodici, ai due lati del nemico spuntano DUE RACCHETTE GIGANTI, una rossa e una nera: stavolta la
-- pallina e' LUI! "PING!" da una parte, "PONG!" dall'altra (ogni volta il cerchio sotto di lui e'
-- l'avviso), poi una racchetta sale in alto e chiude lo scambio con una schiacciata: "SMASH!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local BLACK = Color3.fromRGB(25, 25, 30)
	local WOOD = Color3.fromRGB(210, 170, 110)
	local BALL = Color3.fromRGB(255, 250, 240)

	local function rally(ps, item, w)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local e = S.enemy(u, 45)
		if not e then
			return
		end
		w.pingBusy = true
		G.after(2.8, function()
			w.pingBusy = nil
		end, "ping pong libero")
		local k = S.mul(item)
		local cR = item.colors[1] or Color3.fromRGB(220, 30, 35)
		local c = G.fxColor(item.fx, BALL)
		local L = 2.9
		local pads = {}
		for i = 1, 2 do
			pads[i] = {
				face = S.part({ shape = "Cylinder", size = Vector3.new(0.4, 4.4, 4.4), color = (i == 1) and cR or BLACK, life = L }),
				grip = S.part({ size = Vector3.new(0.7, 2.6, 0.5), color = item.colors[2] or WOOD, mat = "Wood", life = L }),
			}
		end
		-- st.c = centro dello scambio (bloccato a ogni avviso), sw[i] = quanto la racchetta i e' "caricata"
		local d = G.flatDir(G.pos(u), G.pos(e))
		if d.Magnitude < 0.1 then
			d = Vector3.new(0, 0, -1)
		end
		local side = Vector3.new(-d.Z, 0, d.X)
		local st = { c = S.ground(G.pos(e)), sw = { 0, 0 }, smash = 0 }
		S.loop(function(dt, t)
			if not pads[1].face.Parent then
				return false
			end
			for i = 1, 2 do
				local sgn = (i == 1) and -1 or 1
				local p = st.c + side * sgn * (4.2 + st.sw[i] * 2) + UP * 3
				local cf = CFrame.lookAt(p, p + side * sgn)
				if i == 2 and st.smash > 0 then
					local q = st.c + UP * (3 + 6 * st.smash)
					cf = CFrame.lookAt(q, q - UP + d * 0.01)
				end
				pads[i].face.CFrame = cf * CFrame.Angles(0, math.pi / 2, 0)
				pads[i].grip.CFrame = cf * CFrame.new(0, -3, 0)
			end
			return u.alive
		end, L)
		S.say(u.model, "SCAMBIO!", c, 0.6)
		local function shot(i, word, at, dmg, opts)
			if not (u.alive and e.alive) then
				return
			end
			S.anim(0.12, function(a)
				st.sw[i] = 1 - a
			end)
			S.show("label", st.c + UP * 6, { tx = word, c = (i == 1) and cR or BALL, size = 1 })
			S.fx("pop", { c = BALL, pos = st.c + UP * 2.5, r = 1.5 })
			S.hit(u, at, 3.2, dmg, opts)
		end
		local function ready(i, t)
			if not e.alive then
				return
			end
			st.c = S.ground(G.pos(e))
			S.warn(st.c, 2.6, t, c)
			S.anim(t, function(a)
				st.sw[i] = a
			end)
		end
		ready(1, 0.6)
		S.seq({
			{ 0.6, function()
				shot(1, "PING!", st.c - side * 1.5, 4 * k, { knock = 14, up = 6, fx = item.fx, bag = w })
			end },
			{ 0.75, function() ready(2, 0.55) end },
			{ 1.3, function()
				shot(2, "PONG!", st.c + side * 1.5, 4 * k, { knock = 14, up = 6, fx = item.fx, bag = w })
			end },
			-- la racchetta nera sale e schiaccia
			{ 1.45, function()
				if not e.alive then
					return
				end
				st.c = S.ground(G.pos(e))
				S.warn(st.c, 3, 0.65, cR)
				S.anim(0.5, function(a)
					st.smash = S.ease.out(a)
				end)
			end },
			{ 2.1, function()
				S.anim(0.1, function(a)
					st.smash = 1 - a * 0.85
				end)
				if not (u.alive and e.alive) then
					return
				end
				S.show("label", st.c + UP * 7, { tx = "SMASH!", c = cR, size = 1.4 })
				S.shake(st.c, 0.6)
				S.hit(u, st.c, 3, 7 * k, { knock = 8, stun = 0.6, fx = item.fx, bag = w })
			end },
			{ 2.4, function()
				for i = 1, 2 do
					S.fade(pads[i].face, 0.3)
					S.fade(pads[i].grip, 0.3)
				end
			end },
		})
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or w.pingBusy or (w.n or 1) % 12 ~= 1 then
				return
			end
			rally(ps, item, w)
		end,
	}
end
