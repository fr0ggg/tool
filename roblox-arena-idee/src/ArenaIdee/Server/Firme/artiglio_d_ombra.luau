-- ARTIGLIO D'OMBRA (stella M, melee): i tre graffi d'ombra restano. Al primo colpo e poi ogni tre dalla tua
-- ombra si stacca una macchia nera che scivola per terra fino al nemico e si rialza: e' un GATTINO D'OMBRA
-- con due occhi gialli ("MIAO?"). Si acquatta e scodinzola col sedere, a destra e a sinistra, come fanno i
-- gatti prima del salto (il cerchio e' l'avviso)... poi BALZO! "MIAO!": tre graffi viola in aria, uno dopo
-- l'altro, e il nemico resta un attimo al buio. Il gattino fa le fusa ("PRRR...") e torna ombra.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local INK = Color3.fromRGB(25, 15, 40)
	local EYE = Color3.fromRGB(255, 220, 60)

	local function kitty(ps, item, w)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local e = S.enemy(u, 40)
		local P = e and S.ground(G.pos(e)) or S.aim(u, ps.aim, 20)
		local k = S.mul(item)
		local c = G.fxColor(item.fx, item.colors[2] or Color3.fromRGB(150, 70, 220))
		local ink = item.colors[1] or INK
		local O = S.ground(G.pos(u))
		local d = G.flatDir(O, P)
		if d.Magnitude < 0.5 then
			d = S.dir(u, ps.aim)
		end
		local side = Vector3.new(-d.Z, 0, d.X)
		local Q = P - d * 4.5 -- dove si acquatta
		-- la macchia d'ombra che scivola
		local blob = S.part({ shape = "Cylinder", size = Vector3.new(0.15, 2.4, 2.4), color = ink, transp = 0.2, life = 0.8 })
		S.anim(0.55, function(a)
			if blob.Parent then
				blob.CFrame = CFrame.new(O:Lerp(Q, a) + UP * 0.1) * CFrame.Angles(0, 0, math.pi / 2)
			end
		end, function()
			S.remove(blob)
		end)
		-- il gattino: pezzi con la loro posizione rispetto al punto K
		local bits = {}
		local function add(spec, off, rear)
			spec.life = 2.8
			spec.transp = 1
			bits[#bits + 1] = { p = S.part(spec), off = off, rear = rear }
		end
		add({ size = Vector3.new(1.5, 1.2, 2.4), color = ink }, CFrame.new(0, 0.9, 0.4), true)
		add({ shape = "Ball", size = Vector3.new(1.5, 1.5, 1.5), color = ink }, CFrame.new(0, 1.5, -1.1))
		add({ shape = "Wedge", size = Vector3.new(0.3, 0.7, 0.6), color = ink }, CFrame.new(-0.45, 2.4, -1.1))
		add({ shape = "Wedge", size = Vector3.new(0.3, 0.7, 0.6), color = ink }, CFrame.new(0.45, 2.4, -1.1))
		add({ shape = "Ball", size = Vector3.new(0.35, 0.35, 0.35), color = EYE, neon = true }, CFrame.new(-0.35, 1.65, -1.8))
		add({ shape = "Ball", size = Vector3.new(0.35, 0.35, 0.35), color = EYE, neon = true }, CFrame.new(0.35, 1.65, -1.8))
		add({ size = Vector3.new(0.3, 0.3, 1.8), color = ink }, CFrame.new(0, 1.7, 2.1) * CFrame.Angles(0.8, 0, 0), true)
		local st = { pos = Q, up = 0, wig = 0, on = false }
		S.loop(function()
			if not bits[1].p.Parent then
				return false
			end
			if st.on then
				local K = S.face(st.pos + UP * st.up, d)
				for i = 1, #bits do
					local b = bits[i]
					local off = b.off
					if b.rear then
						off = CFrame.Angles(0, st.wig, 0) * off
					end
					b.p.CFrame = K * off
				end
			end
			return true
		end, 2.8)
		S.seq({
			{ 0.55, function()
				st.on = true
				for i = 1, #bits do
					bits[i].p.Transparency = 0.05
				end
				S.say(bits[2].p, "MIAO?", EYE, 0.8)
				S.warn(P, 3.2, 0.95, c)
			end },
			-- scodinzola col sedere
			{ 0.7, function()
				S.show("label", Q + UP * 4, { tx = "WIGGLE WIGGLE...", c = c, size = 0.7 })
				S.anim(0.75, function(a)
					st.wig = 0.35 * math.sin(a * math.pi * 6)
					st.up = -0.3 * a
				end)
			end },
			-- balzo
			{ 1.5, function()
				st.wig = 0
				S.anim(0.22, function(a)
					st.pos = Q:Lerp(P - d * 0.8, a)
					st.up = 3 * math.sin(a * math.pi)
				end)
				S.say(bits[2].p, "MIAO!", EYE, 0.6)
			end },
		})
		for i = 1, 3 do
			S.seq({ { 1.72 + (i - 1) * 0.14, function()
				if not u.alive then
					return
				end
				local mid = P + UP * 2.5 + side * ((i - 2) * 0.9)
				local sc = S.part({ size = Vector3.new(0.25, 3.4, 0.25), cf = CFrame.lookAt(mid, mid + d) * CFrame.Angles(0, 0, 0.6), color = c, neon = true, life = 0.6 })
				S.fade(sc, 0.5)
				S.hit(u, P, 3.2, 4 * k, { knock = 6, fx = item.fx, bag = w, slow = (i == 3) and 1.5 or nil })
				if i == 3 then
					S.show("tint", P, { c = INK, r = 4, dur = 0.8 })
					S.show("label", P + UP * 6, { tx = "GRAFF!", c = c, size = 1.1 })
				end
			end } })
		end
		S.seq({ { 2.3, function()
			if bits[2].p.Parent then
				S.say(bits[2].p, "PRRR...", EYE, 0.5)
			end
			for i = 1, #bits do
				S.fade(bits[i].p, 0.4)
			end
			S.fx("poof", { c = ink, pos = P, r = 2 })
		end } })
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 3 ~= 1 then
				return
			end
			kitty(ps, item, w)
		end,
	}
end
