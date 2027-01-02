-- CARTELLO STRADALE (stella S, melee): lo stacchi dal palo e lo usi come una mazza, come sempre. Al primo
-- colpo e poi ogni quattro, accanto al nemico spunta un cartello tutto nuovo: un rombo giallo con disegnata
-- una mamma papera e i suoi piccoli, "ATTENZIONE: ATTRAVERSAMENTO PAPERE!". Sull'asfalto si dipingono le
-- strisce pedonali proprio sotto di lui (l'avviso) e i paperotti attraversano in fila indiana, "PIO PIO!",
-- spingendolo a ogni passo. Per ultima passa la mamma papera, grande come un furgone: "QUA!", e lo spazza
-- via col petto. Dall'altra parte i piccoli si girano a salutare: "PIO!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local YEL = Color3.fromRGB(255, 215, 40)
	local ORANGE = Color3.fromRGB(255, 140, 30)
	local WHITE = Color3.fromRGB(245, 245, 245)
	local GREY = Color3.fromRGB(150, 150, 160)
	local NK = 4

	local function duck(scale, L)
		local s = scale
		return {
			body = S.part({ shape = "Ball", size = Vector3.new(1.4 * s, 1.1 * s, 1.6 * s), color = YEL, life = L }),
			head = S.part({ shape = "Ball", size = Vector3.new(0.9 * s, 0.9 * s, 0.9 * s), color = YEL, life = L }),
			beak = S.part({ size = Vector3.new(0.5 * s, 0.2 * s, 0.5 * s), color = ORANGE, life = L }),
			s = s,
		}
	end

	local function place(dk, p, dir, t)
		local s = dk.s
		local bob = math.abs(math.sin(t * 14)) * 0.25 * s
		local f = S.face(p + UP * (0.6 * s + bob), dir) * CFrame.Angles(0, 0, math.sin(t * 14) * 0.15)
		dk.body.CFrame = f
		dk.head.CFrame = f * CFrame.new(0, 0.7 * s, -0.6 * s)
		dk.beak.CFrame = f * CFrame.new(0, 0.6 * s, -1.15 * s)
	end

	local function crossing(ps, item, w)
		local u = ps.unit
		local e = u and u.alive and u.root and S.enemy(u, 45)
		if not e then
			return
		end
		w.anT = G.now() + 3.4
		local k = S.mul(item)
		local bag = { item = item }
		local cS = item.colors[1] or WHITE
		local c = G.fxColor(item.fx, item.colors[2] or Color3.fromRGB(220, 50, 50))
		local P = S.ground(G.pos(e))
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.1 then
			d = S.dir(u, ps.aim)
		end
		local sd = Vector3.new(-d.Z, 0, d.X)
		local A = P - sd * 10
		local B = P + sd * 10
		local L = 3.4
		for i = -2, 2 do
			S.part({ size = Vector3.new(1.1, 0.12, 5), cf = S.face(P + sd * (i * 2) + UP * 0.06, d), color = cS, life = L })
		end
		local signAt = A + d * 3.5
		S.part({ shape = "Cylinder", size = Vector3.new(5, 0.3, 0.3), cf = CFrame.new(signAt + UP * 2.5) * CFrame.Angles(0, 0, math.pi / 2), color = GREY, mat = "Metal", life = L })
		local board = S.part({ size = Vector3.new(2.6, 2.6, 0.2), cf = S.face(signAt + UP * 5.6, -d) * CFrame.Angles(0, 0, math.pi / 4), color = YEL, life = L })
		S.say(board, "ATTENZIONE: ATTRAVERSAMENTO PAPERE!", YEL, 0.9)
		S.warn(P, 3, 1.0, c)
		local ducks = {}
		for i = 1, NK do
			ducks[i] = duck(1, L)
		end
		local mom = duck(3.2, L)
		local seen = {}
		for i = 1, NK do
			seen[i] = {}
		end
		local seenM = {}
		local prevM = nil
		local prev = {}
		S.loop(function(dt, t)
			if not mom.body.Parent then
				return false
			end
			for i = 1, NK do
				-- ogni paperotto parte 0,15 s dopo il precedente e attraversa in 1,4 s
				local a = math.max(0, math.min(1, (t - 0.3 - (i - 1) * 0.15) / 1.4))
				local p = A:Lerp(B, a)
				place(ducks[i], p, (a >= 1) and -sd or sd, t)
				if a > 0 and a < 1 and u.alive then
					S.sweep(u, prev[i] or p, p, 1.6, 2 * k, { knock = 7, fx = item.fx, bag = bag }, seen[i])
				end
				prev[i] = p
			end
			local am = math.max(0, math.min(1, (t - 1.5) / 0.9))
			local pm = A:Lerp(B, am) - sd * 3 * (1 - am)
			place(mom, pm, sd, t * 0.6)
			if am > 0 and am < 1 and u.alive then
				S.sweep(u, (prevM or pm) + UP, pm + UP, 3, 8 * k, { knock = 30, up = 8, fx = item.fx, bag = bag }, seenM)
			end
			prevM = pm
			return u.alive
		end, L)
		S.seq({
			{ 0.6, function()
				S.say(ducks[1].head, "PIO PIO!", YEL, 0.6)
			end },
			{ 1.25, function()
				S.warn(P, 3.5, 0.7, c)
			end },
			{ 1.9, function()
				S.say(mom.head, "QUA!", ORANGE, 0.6)
				S.show("label", P + UP * 6, { tx = "QUA!", c = YEL, size = 1.3 })
			end },
			{ 2.6, function()
				S.say(ducks[NK].head, "PIO!", YEL, 0.5)
				S.show("confetti", B + UP * 3, { c = YEL, c2 = cS, n = 8 })
			end },
			{ 3.0, function()
				for i = 1, NK do
					S.fade(ducks[i].body, 0.3)
					S.fade(ducks[i].head, 0.3)
					S.fade(ducks[i].beak, 0.3)
				end
				S.fade(mom.body, 0.3)
				S.fade(mom.head, 0.3)
				S.fade(mom.beak, 0.3)
				S.fade(board, 0.3)
			end },
		})
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 4 ~= 1 or G.now() < (w.anT or 0) then
				return
			end
			crossing(ps, item, w)
		end,
	}
end
