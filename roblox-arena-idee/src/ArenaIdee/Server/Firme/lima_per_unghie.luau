-- LIMA PER UNGHIE (stella S, melee): le due limatine velocissime restano. Al primo colpo e poi ogni tre la
-- lima diventa gigante, si sdraia per terra come una TAVOLA DA NEVE e parte da sola: "PISTAAA!". Sfreccia
-- dritta attraverso il nemico lasciando una scia di brillantini rosa (il cerchio avvisa), fa una curva larga
-- dietro di lui, torna e frena di traverso proprio al suo fianco come uno snowboarder: "SKRRRT!", e la frenata
-- gli tira addosso un'onda di polverina rosa che lo spinge via. Poi si pianta in piedi nel pavimento: "ZIC!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local PINK = Color3.fromRGB(245, 140, 180)
	local GRIT = Color3.fromRGB(255, 200, 220)
	local GREY = Color3.fromRGB(160, 160, 170)

	local function go(ps, item, w)
		local u = ps.unit
		local e = u and u.alive and u.root and S.enemy(u, 45)
		if not e then
			return
		end
		w.limaT = G.now() + 3
		local k = S.mul(item)
		local bag = { item = item }
		local cP = item.colors[1] or PINK
		local cG = item.colors[2] or GREY
		local c = G.fxColor(item.fx, cP)
		local P = S.ground(G.pos(e))
		local A = S.ground(G.pos(u))
		local d = G.flatDir(A, P)
		if d.Magnitude < 0.1 then
			d = S.dir(u, ps.aim)
		end
		local side = Vector3.new(-d.Z, 0, d.X)
		A = A + d * 3
		local E = P + d * 5
		local E2 = E + side * 4.4
		local S2 = P + d * 1.2 + side * 2.8
		local L = 2.9
		local board = S.part({ size = Vector3.new(1.6, 0.35, 8), color = cG, mat = "Metal", life = L })
		local grit = S.part({ size = Vector3.new(1.3, 0.1, 7.4), color = cP, mat = "Sand", life = L })
		-- pos = punto a terra, mv = direzione di marcia, yaw = traverso, roll = sul filo, stand = in piedi
		local st = { pos = A, mv = d, yaw = 0, roll = 0, stand = 0, last = A, trail = 0, ride = false }
		local seen = {}
		S.loop(function(dt, t)
			if not board.Parent then
				return false
			end
			local cf = CFrame.lookAt(st.pos, st.pos + st.mv) * CFrame.Angles(0, st.yaw, st.roll)
			cf = cf * CFrame.new(0, 0.4, 0) * CFrame.Angles(st.stand * math.pi / 2, 0, 0) * CFrame.new(0, st.stand * 3.6, 0)
			board.CFrame = cf
			grit.CFrame = cf * CFrame.new(0, 0.2, 0)
			if st.ride then
				st.trail = st.trail + dt
				if st.trail > 0.12 then
					st.trail = 0
					S.show("sparkle", st.pos + UP * 0.5, { c = GRIT, c2 = cP, n = 4, r = 1 })
				end
				if st.armed and u.alive and w.item == item then
					S.sweep(u, st.last + UP, st.pos + UP, 2.2, 4 * k, { knock = 12, up = 6, fx = item.fx, bag = bag }, seen)
				end
			end
			st.last = st.pos
			return u.alive
		end, L)
		S.say(board, "PISTAAA!", cP, 0.6)
		S.warn(P, 3, 0.85, c)
		S.seq({
			{ 0.4, function()
				st.ride = true
				S.anim(0.5, function(a)
					st.pos = A:Lerp(E, a)
				end)
			end },
			{ 0.6, function()
				st.armed = true
			end },
			{ 0.9, function()
				st.ride = false
				st.armed = false
				S.anim(0.4, function(a)
					local an = a * math.pi
					st.pos = E + d * math.sin(an) * 2.2 + side * (2.2 - math.cos(an) * 2.2)
					st.mv = (d * math.cos(an) + side * math.sin(an))
				end)
			end },
			{ 1.15, function()
				if u.alive then
					S.warn(P, 4, 0.8, cP)
				end
			end },
			{ 1.3, function()
				local from = st.pos
				st.mv = (S2 - E2).Unit
				S.anim(0.35, function(a)
					st.pos = from:Lerp(S2, S.ease.out(a))
				end)
			end },
			{ 1.65, function()
				S.anim(0.2, function(a)
					st.yaw = a * math.pi / 2
					st.roll = -0.45 * a
				end)
				S.show("label", S2 + UP * 4, { tx = "SKRRRT!", c = cP, size = 1 })
			end },
			{ 1.95, function()
				if not (u.alive and w.item == item) then
					return
				end
				local dirP = G.flatDir(S2, P)
				if dirP.Magnitude < 0.1 then
					dirP = d
				end
				S.show("smoke", P + UP, { c = GRIT, c2 = cP, n = 12, r = 4 })
				S.show("props", S2 + UP, { c = cP, c2 = GRIT, mode = "ball", n = 8, r = 2 })
				S.cone(u, S2 - dirP * 1.5, dirP, 8, 80, 6 * k, { knock = 24, slow = 1.5, fx = item.fx, bag = bag })
			end },
			{ 2.2, function()
				st.roll = 0
				S.anim(0.25, function(a)
					st.stand = S.ease.back(a)
				end, function()
					S.say(board, "ZIC!", cP, 0.4)
				end)
			end },
			{ 2.65, function()
				S.fade(board, 0.2)
				S.fade(grit, 0.2)
			end },
		})
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 3 ~= 1 or G.now() < (w.limaT or 0) then
				return
			end
			go(ps, item, w)
		end,
	}
end
