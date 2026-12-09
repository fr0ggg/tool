-- SALTO DELLA PULCE (stella N, move): fai il tuo salto altissimo come sempre. In piu' dalla tua spalla
-- salta giu' PULCINA, la tua allenatrice: si accuccia e carica le zampe a scatto "CLIC... CLIC... CLIC!"
-- (la barra si riempie), poi "SCLAK!" parte come una pallina impazzita. Rimbalza sul nemico tre volte, e
-- ogni volta prima si accende il cerchio dove cadra': "BOING!" "BOING!" "BOOOING!". All'ultimo rimbalzo
-- schizza in cielo e sparisce con un luccichio: "RECORD!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local EYE = Color3.fromRGB(255, 255, 255)
	local STAR = Color3.fromRGB(255, 225, 90)

	local function flea(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local cB = item.colors[1] or Color3.fromRGB(130, 70, 40)
		local cL = item.colors[2] or Color3.fromRGB(40, 30, 25)
		local c = G.fxColor(item.fx, STAR)
		local L = 3.4
		local body = S.part({ shape = "Ball", size = Vector3.new(1.1, 1.3, 1.5), color = cB, life = L })
		local head = S.part({ shape = "Ball", size = Vector3.new(0.6, 0.6, 0.6), color = cB, life = L })
		local eye = S.part({ shape = "Ball", size = Vector3.new(0.3, 0.3, 0.3), color = EYE, life = L })
		local legs = {}
		for i = 1, 2 do
			legs[i] = S.part({ size = Vector3.new(0.2, 0.2, 1.4), color = cL, life = L })
		end
		local O = G.pos(u)
		local d = S.dir(u, ps.aim)
		local st = { pos = O + UP * 3, squash = 0, dir = d }
		S.loop(function(dt, t)
			if not body.Parent then
				return false
			end
			local cf = S.face(st.pos, st.dir)
			local q = st.squash
			body.CFrame = cf * CFrame.new(0, 0.65 - q * 0.25, 0)
			head.CFrame = cf * CFrame.new(0, 0.9 - q * 0.3, -0.85)
			eye.CFrame = cf * CFrame.new(0.15, 1.05 - q * 0.3, -1.05)
			for i = 1, 2 do
				local sg = i == 1 and -1 or 1
				legs[i].CFrame = cf * CFrame.new(sg * 0.6, 0.5, 0.3) * CFrame.Angles(-0.4 - q * 0.9, 0, 0) * CFrame.new(0, 0, 0.4)
			end
			return true
		end, L)
		-- salta giu' dalla spalla accanto a te
		local F = S.ground(O + Vector3.new(-d.Z, 0, d.X) * 2.5)
		S.anim(0.3, function(a)
			st.pos = (O + UP * 3):Lerp(F, a) + UP * (3 * a * (1 - a))
		end)
		S.say(head, "TIENIMI IL TEMPO!", STAR, 0.6)
		S.show("meter", F + UP * 4, { tx = "SCATTO", c = c, dur = 0.55 })
		for i = 1, 3 do
			G.after(0.35 + i * 0.15, function()
				st.squash = i / 3
				S.show("label", F + UP * (2.5 + i * 0.5), { tx = i < 3 and "CLIC..." or "CLIC!", c = cL, size = 0.6 })
			end, "pulce carica")
		end
		local P = F
		local function bounce(at, n, fly, arc)
			local Q
			G.after(at - 0.6, function()
				if not u.alive then
					return
				end
				local e = S.enemy(u, 55)
				Q = S.ground(e and G.pos(e) or (P + d * 6))
				S.warn(Q, 2.6, 0.6, c)
			end, "pulce mira")
			G.after(at - fly, function()
				if not (Q and u.alive) then
					return
				end
				if n == 1 then
					st.squash = 0
					S.show("label", P + UP * 3, { tx = "SCLAK!", c = cB, size = 1 })
				end
				local A = P
				st.dir = G.flatDir(A, Q)
				S.anim(fly, function(a)
					st.pos = A:Lerp(Q, a) + UP * (4 * arc * a * (1 - a))
				end, function()
					P = Q
					st.squash = 0.6
					G.after(0.08, function()
						st.squash = 0
					end, "pulce molla")
					local big = n == 3
					S.show("label", Q + UP * 4, { tx = big and "BOOOING!" or "BOING!", c = c, size = big and 1.3 or 0.9 })
					S.fx("thud", { pos = Q, r = 2 })
					S.hit(u, Q, 2.6, (big and 6 or 3) * k, { knock = big and 18 or 6, up = big and 22 or 6, fx = item.fx, bag = bag })
				end)
			end, "pulce salto")
		end
		bounce(1.1, 1, 0.25, 4)
		bounce(1.65, 2, 0.4, 6)
		bounce(2.2, 3, 0.4, 7)
		-- RECORD! schizza in cielo
		G.after(2.3, function()
			local A = st.pos
			S.anim(0.5, function(a)
				st.pos = A + UP * (30 * a)
			end, function()
				S.show("sparkle", A + UP * 30, { c = STAR, n = 8 })
				S.show("label", A + UP * 6, { tx = "RECORD!", c = STAR, size = 1.2 })
				S.remove(body)
				S.remove(head)
				S.remove(eye)
				for i = 1, 2 do
					S.remove(legs[i])
				end
			end)
		end, "pulce record")
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			flea(ps, item)
		end,
	}
end
