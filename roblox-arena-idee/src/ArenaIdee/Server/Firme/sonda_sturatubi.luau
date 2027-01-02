-- SONDA STURATUBI (stella N, melee): le frustate con la spirale che trapassa restano. Al primo colpo e poi
-- ogni quattro la molla si srotola per terra serpeggiando fino al nemico ("SROTOLO!") e gli si infila tra i
-- piedi: "SI E' INCASTRATA!". Tu giri la manovella, "CRIC CRIC CRIC!", la punta frulla sotto di lui... e
-- "POP!": la sonda tira fuori la cosa che tappava il tubo (un calzino, una ciabatta, le chiavi di casa...)
-- che vola in alto e gli ricade in testa: "BONK!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local STEEL = Color3.fromRGB(185, 190, 200)
	local RED = Color3.fromRGB(215, 45, 40)
	local N = 9
	local FOUND = {
		{ "UN CALZINO?!", Vector3.new(0.8, 0.4, 1.8), Color3.fromRGB(240, 120, 170) },
		{ "UNA CIABATTA?!", Vector3.new(1.1, 0.4, 2.2), Color3.fromRGB(80, 170, 230) },
		{ "LE CHIAVI DI CASA!", Vector3.new(0.6, 0.2, 1.4), Color3.fromRGB(240, 200, 70) },
		{ "UN TRENINO?!", Vector3.new(1, 1, 2), Color3.fromRGB(60, 180, 90) },
	}

	local function unclog(ps, item, w)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local e = S.enemy(u, 40)
		if not e then
			return
		end
		local k = S.mul(item)
		local cS = item.colors[1] or STEEL
		local cR = item.colors[2] or RED
		local c = G.fxColor(item.fx, cR)
		local me = G.pos(u)
		local P = S.ground(G.pos(e))
		local d = G.flatDir(me, P)
		if d.Magnitude < 0.1 then
			d = S.dir(u, ps.aim)
		end
		local side = Vector3.new(-d.Z, 0, d.X)
		local A = S.ground(me + d * 1.5) + UP * 0.6
		local B = P + UP * 0.6
		local L = 3.1
		local coil = {}
		for i = 1, N do
			coil[i] = S.part({ shape = "Ball", size = Vector3.new(0.7, 0.7, 0.7), color = (i == N) and cR or cS, mat = "Metal", life = L })
		end
		local drum = S.part({ shape = "Cylinder", size = Vector3.new(0.8, 2, 2), color = cR, life = L })
		local crank = S.part({ size = Vector3.new(0.3, 1.4, 0.3), color = cS, mat = "Metal", life = L })
		local st = { ext = 0, wob = 0.8, turn = 0, rate = 0 }
		S.loop(function(dt, t)
			if not drum.Parent then
				return false
			end
			st.turn = st.turn + dt * st.rate
			local base = S.face(A + UP * 0.6 - d * 0.6, d)
			drum.CFrame = base * CFrame.Angles(st.turn, 0, 0)
			crank.CFrame = base * CFrame.Angles(st.turn, 0, 0) * CFrame.new(1, 0.6, 0)
			for i = 1, N do
				local f = (i / N) * st.ext
				local wave = math.sin(f * math.pi * 4 - t * 8 + st.turn) * st.wob * math.sin(f * math.pi)
				coil[i].CFrame = CFrame.new(A:Lerp(B, f) + side * wave)
			end
			return true
		end, L)
		S.say(u.model, "SROTOLO!", cR, 0.6)
		for i = 1, 3 do
			S.warn(A:Lerp(B, i / 3), 1.8, 0.75, c)
		end
		local found = FOUND[math.random(1, #FOUND)]
		S.seq({
			{ 0.15, function()
				S.anim(0.5, function(a)
					st.ext = S.ease.out(a)
				end)
			end },
			{ 0.75, function()
				if u.alive then
					S.line(u, A, B, 1.6, 5 * k, { knock = 6, fx = item.fx, bag = w })
				end
				S.say(B + UP * 4, "SI E' INCASTRATA!", cS, 0.8)
				S.warn(P, 3.5, 0.8, c)
				st.wob = 0.2
			end },
			{ 1.0, function()
				S.say(drum, "CRIC CRIC CRIC!", cR, 0.6)
				st.rate = 14
				st.wob = 0.5
			end },
			{ 1.55, function()
				if not u.alive then
					return
				end
				S.show("label", P + UP * 4, { tx = "FRRRR!", c = cS, size = 0.9 })
				S.show("smoke", P + UP, { c = Color3.fromRGB(150, 130, 110), n = 4 })
				S.hit(u, P, 3.5, 3 * k, { knock = 2, stun = 0.4, fx = item.fx, bag = w })
			end },
			{ 1.7, function()
				S.say(u.model, "TIRA!", cR, 0.5)
				S.warn(P, 4, 0.65, c)
				st.rate = 0
			end },
			{ 2.35, function()
				S.anim(0.35, function(a)
					st.ext = 1 - a
				end)
				S.show("label", P + UP * 5, { tx = "POP!", c = cR, size = 1.2 })
				if u.alive then
					S.hit(u, P, 4, 7 * k, { knock = 10, up = 12, fx = item.fx, bag = w })
				end
				local obj = S.part({ size = found[2], color = found[3], life = 1.2 })
				S.say(obj, found[1], found[3], 0.9)
				S.fly(obj, P + UP, P + UP * 4.5, 0.6, 7, function()
					S.show("label", P + UP * 7, { tx = "BONK!", c = found[3], size = 1 })
					S.fade(obj, 0.3)
				end, 2)
			end },
		})
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 4 ~= 1 then
				return
			end
			unclog(ps, item, w)
		end,
	}
end
