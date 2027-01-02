-- BANANA BOAT (stella P, mount): la banana gialla a quattro posti che salta e schiaccia resta. Ogni tanto
-- pero' arriva un motoscafo giocattolo che la aggancia con la corda: "SI PARTE!". Il motoscafo si ferma di
-- colpo accanto al nemico e la banana, trascinata dalla corda, fa una CURVA A FRUSTA larghissima (i cerchi
-- sono l'avviso), "CURVAAA!", travolgendo chi c'e'. In fondo si ribalta: "TUTTI IN ACQUA!", "SPLASH!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local SEA = Color3.fromRGB(60, 160, 230)
	local ROPE = 8

	local function whip(me, t, rec)
		local model = me.model
		if not (model and model.Parent and t and t.alive and S.alive(rec)) then
			return false
		end
		local item = rec.item
		local k = S.mul(item)
		local cY = item.colors[1] or Color3.fromRGB(255, 220, 40)
		local cB = Color3.fromRGB(240, 70, 60)
		local c = G.fxColor(item.fx, cY)
		S.hold(me, 3.4)
		local A = S.ground(me.pos)
		local P = S.ground(G.pos(t))
		local d = G.flatDir(A, P)
		if d.Magnitude < 0.1 then
			d = me.facing or Vector3.new(0, 0, -1)
		end
		local side = Vector3.new(-d.Z, 0, d.X)
		-- il motoscafo si ferma di lato al nemico: la banana gira attorno a lui da dietro, passando sul nemico
		local pivot = P + side * ROPE * 0.7 + d * 2
		local a0 = math.atan2((A - pivot).Z, (A - pivot).X)
		local a1 = math.atan2((P - pivot).Z, (P - pivot).X)
		local da = a1 - a0
		while da > math.pi do
			da = da - 2 * math.pi
		end
		while da < -math.pi do
			da = da + 2 * math.pi
		end
		local aEnd = a0 + da * 1.6
		local function flat(v)
			return Vector3.new(v.X, 0, v.Z).Magnitude
		end
		local rA, R = flat(A - pivot), flat(P - pivot)
		-- raggio della frusta: parte da dove sta la banana e arriva sul nemico a meta' curva
		local function radius(f)
			return rA + (R - rA) * math.min(1, f * 1.6)
		end
		local function onArc(f)
			local aa = a0 + (aEnd - a0) * f
			return S.ground(pivot + Vector3.new(math.cos(aa), 0, math.sin(aa)) * radius(f))
		end
		local L = 3.4
		local hull = S.part({ size = Vector3.new(2.6, 1.2, 4.6), color = Color3.new(1, 1, 1), life = L })
		local stripe = S.part({ size = Vector3.new(2.7, 0.4, 4.7), color = cB, life = L })
		local nose = S.part({ shape = "Wedge", size = Vector3.new(2.6, 1.2, 2), color = Color3.new(1, 1, 1), life = L })
		local rope = S.part({ size = Vector3.new(0.2, 0.2, 1), color = Color3.fromRGB(250, 240, 200), mat = "Fabric", life = L })
		local st = { boat = A + d * 3, bd = d, f = 0, swing = false }
		S.loop(function(dt, tt)
			if not (model.Parent and me.alive and hull.Parent) then
				return false
			end
			local bcf = S.face(st.boat + UP * 0.8, st.bd)
			hull.CFrame = bcf
			stripe.CFrame = bcf * CFrame.new(0, -0.1, 0)
			nose.CFrame = bcf * CFrame.new(0, 0, -3.3)
			if st.swing then
				local ang = a0 + (aEnd - a0) * st.f
				me.pos = onArc(st.f)
				me.facing = Vector3.new(-math.sin(ang), 0, math.cos(ang)) * ((da > 0) and 1 or -1)
			end
			local a, b = hull.Position - st.bd * 2.3, me.pos + UP * 1.5
			rope.Size = Vector3.new(0.2, 0.2, math.max(0.1, (b - a).Magnitude))
			rope.CFrame = CFrame.lookAt((a + b) / 2, b)
			return tt < L - 0.05
		end, L)
		S.say(hull, "SI PARTE!", cB, 0.7)
		-- avviso: tre cerchi lungo l'arco della frusta
		for i = 1, 3 do
			S.warn(onArc(i / 3), 4, 1.0, c)
		end
		local bfrom = st.boat
		S.anim(0.8, function(a)
			st.boat = bfrom:Lerp(pivot, S.ease.out(a))
			st.bd = G.flatDir(bfrom, pivot)
			if st.bd.Magnitude < 0.1 then
				st.bd = d
			end
		end)
		local seen = {}
		G.after(1.0, function()
			if not (S.alive(rec) and me.alive) then
				return
			end
			S.say(model, "CURVAAA!", cY, 0.7)
			st.swing = true
			local last = me.pos
			S.anim(0.75, function(a)
				st.f = S.ease.inOut(a)
				local now = onArc(st.f)
				S.sweep(me, last, now, 4, 8 * k, { knock = 22, up = 8, fx = item.fx, bag = rec }, seen)
				last = now
			end, function()
				if S.alive(rec) and me.alive then
					S.warn(me.pos, 5, 0.55, SEA)
				end
			end)
		end, "banana frusta")
		G.after(2.35, function()
			st.swing = false
			if not (S.alive(rec) and me.alive) then
				return
			end
			local Q = me.pos
			S.show("label", Q + UP * 7, { tx = "TUTTI IN ACQUA!", c = SEA, size = 1.2 })
			S.fx("geyser", { c = SEA, pos = Q, r = 5 })
			S.hit(me, Q, 5, 6 * k, { knock = 14, up = 18, fx = item.fx, bag = rec })
			S.say(hull, "OPS!", cB, 0.6)
		end, "banana ribalta")
		G.after(2.8, function()
			for _, p in ipairs({ hull, stripe, nose, rope }) do
				S.fade(p, 0.4)
			end
		end, "banana via")
		return true
	end

	return {
		onUnit = function(u, rec)
			if not u.model then
				return
			end
			u.special = {
				every = 7,
				range = 18,
				pause = 3.4,
				next = G.now() + 0.3,
				fn = function(me, t)
					return whip(me, t, rec)
				end,
			}
		end,
	}
end
