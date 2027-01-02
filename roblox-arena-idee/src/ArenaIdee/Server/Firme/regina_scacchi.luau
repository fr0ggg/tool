-- REGINA DEGLI SCACCHI (stella S, summon): la regina combatte per te come sempre. In piu' ogni tanto chiama
-- un PEDONE: tra lei e il nemico si stende una fila di caselle bianche e nere e il pedoncino ci avanza sopra
-- una casella alla volta, "UN PASSO... UN PASSO...". Arrivato all'ultima casella, proprio sotto il nemico
-- (il cerchio e' l'avviso), "PROMOZIONE!": gli spunta la corona e cresce di colpo fino a diventare una
-- regina gigante che lo sbalza in aria. Poi pesta la casella e l'onda spinge via tutti: "SALUTATE LA REGINA!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local WHITE = Color3.fromRGB(245, 240, 230)
	local BLACK = Color3.fromRGB(35, 35, 40)
	local GOLD = Color3.fromRGB(255, 200, 60)
	local N = 5

	local function promote(me, t, rec)
		if not (t and t.alive and me.alive and S.alive(rec)) then
			return false
		end
		local item = rec.item
		local k = S.mul(item)
		local cW = item.colors[1] or WHITE
		local cG = item.colors[2] or GOLD
		local c = G.fxColor(item.fx, cG)
		local A = S.ground(me.pos)
		local P = S.ground(G.pos(t))
		local d = G.flatDir(A, P)
		if d.Magnitude < 0.1 then
			d = Vector3.new(0, 0, -1)
		end
		S.hold(me, 3.2)
		me.facing = d
		local L = 3.4
		local first = A + d * 2.5
		local step = (P - first) / (N - 1)
		local tiles = {}
		for i = 1, N do
			local q = first + step * (i - 1)
			tiles[i] = S.part({ size = Vector3.new(2.6, 0.2, 2.6), cf = S.face(q + UP * 0.1, d), color = (i % 2 == 0) and BLACK or cW, life = L })
		end
		local base = S.part({ shape = "Cylinder", size = Vector3.new(0.4, 1.6, 1.6), color = BLACK, life = L })
		local body = S.part({ shape = "Cylinder", size = Vector3.new(1.6, 0.9, 0.9), color = BLACK, life = L })
		local head = S.part({ shape = "Ball", size = Vector3.new(1, 1, 1), color = BLACK, life = L })
		local crown = S.part({ shape = "Cylinder", size = Vector3.new(0.5, 1, 1), color = cG, neon = true, transp = 1, life = L })
		local st = { pos = first, hop = 0, sc = 1 }
		S.loop(function()
			if not base.Parent then
				return false
			end
			local p = st.pos + UP * st.hop
			local s = st.sc
			base.Size = Vector3.new(0.4 * s, 1.6 * s, 1.6 * s)
			base.CFrame = CFrame.new(p + UP * 0.2 * s) * CFrame.Angles(0, 0, math.pi / 2)
			body.Size = Vector3.new(1.6 * s, 0.9 * s, 0.9 * s)
			body.CFrame = CFrame.new(p + UP * 1.2 * s) * CFrame.Angles(0, 0, math.pi / 2)
			head.Size = Vector3.new(s, s, s)
			head.CFrame = CFrame.new(p + UP * 2.3 * s)
			crown.Size = Vector3.new(0.5 * s, 1 * s, 1 * s)
			crown.CFrame = CFrame.new(p + UP * 2.95 * s) * CFrame.Angles(0, 0, math.pi / 2)
			return true
		end, L)
		S.say(me.model, "PEDONE, AVANTI!", cG, 0.7)
		local steps = {}
		for i = 2, N do
			steps[#steps + 1] = { 0.15 + 0.3 * (i - 1), function()
				local from = st.pos
				local to = first + step * (i - 1)
				S.anim(0.24, function(a)
					st.pos = from:Lerp(to, a)
					st.hop = math.sin(a * math.pi) * 1.4
				end)
				if i == 2 or i == 4 then
					S.say(head, "UN PASSO...", cW, 0.4)
				end
			end }
		end
		S.seq(steps)
		S.seq({
			{ 0.9, function()
				S.warn(P, 4, 0.9, c)
			end },
			{ 1.45, function()
				crown.Transparency = 0
				head.Color = cW
				body.Color = cW
				base.Color = cW
				S.show("label", P + UP * 5, { tx = "PROMOZIONE!", c = cG, size = 1.2 })
				S.show("sparkle", P + UP * 2, { c = cG, n = 10 })
				S.anim(0.35, function(a)
					st.sc = 1 + 2.4 * S.ease.back(a)
				end)
			end },
			{ 1.8, function()
				if not (me.alive and S.alive(rec)) then
					return
				end
				S.fx("pulse", { c = c, pos = P, r = 4 })
				S.hit(me, P, 4, 10 * k, { knock = 8, up = 22, fx = item.fx, bag = rec })
				S.warn(P, 6, 0.7, c)
			end },
			{ 2.5, function()
				if not (me.alive and S.alive(rec)) then
					return
				end
				S.anim(0.15, function(a)
					st.hop = math.sin(a * math.pi) * 2
				end)
				S.say(head, "SALUTATE LA REGINA!", cG, 0.8)
				S.show("ring", P + UP * 0.5, { c = cG, r = 6 })
				S.shake(P, 0.4)
				S.hit(me, P, 6, 6 * k, { knock = 26, fx = item.fx, bag = rec })
			end },
			{ 3.0, function()
				S.fade(base, 0.3)
				S.fade(body, 0.3)
				S.fade(head, 0.3)
				S.fade(crown, 0.3)
				for i = 1, N do
					S.fade(tiles[i], 0.3)
				end
				S.release(me)
			end },
		})
		return true
	end

	return {
		onUnit = function(u, rec)
			u.special = {
				every = 7,
				range = 32,
				pause = 3.2,
				fn = function(me, t)
					return promote(me, t, rec)
				end,
			}
		end,
	}
end
