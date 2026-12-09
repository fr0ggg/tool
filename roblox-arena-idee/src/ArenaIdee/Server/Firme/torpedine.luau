-- TORPEDINE (stella I, aura): la scarica tutt'intorno a te resta. In piu' una torpedine piatta ti plana
-- accanto e si stacca le sue due "pile": una rossa "+" e una blu "-" volano ai lati del nemico e fra loro
-- crepita un arco (cerchio giallo = avviso). "ZAC!": il circuito si chiude e lui resta intorpidito.
-- Poi "INVERTI!": le pile si scambiano di posto girandogli attorno e chiudono il circuito una seconda volta.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local YEL = Color3.fromRGB(255, 230, 60)
	local RED = Color3.fromRGB(255, 70, 60)
	local BLUE = Color3.fromRGB(60, 120, 255)

	local function run(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local c = G.fxColor(item.fx, YEL)
		local sz = math.clamp(item.size or 1, 0.8, 1.5)
		local d = S.dir(u, ps.aim)
		local ray = S.model(item, { height = 2 })
		S.remove(ray, 3.6)
		local pile = {
			S.part({ shape = "Ball", size = Vector3.new(1.3, 1.3, 1.3) * sz, color = RED, neon = true, life = 3.4 }),
			S.part({ shape = "Ball", size = Vector3.new(1.3, 1.3, 1.3) * sz, color = BLUE, neon = true, life = 3.4 }),
		}
		S.say(pile[1], "+", RED, 3)
		S.say(pile[2], "-", BLUE, 3)
		local st = { free = false }
		local function rayPos()
			return G.pos(u) + UP * 4 - d * 1.5
		end
		-- la torpedine ondeggia sopra di te come in acqua; le pile restano sulle ali finche' non partono
		S.loop(function(dt, t)
			if not (ray.Parent and u.alive) then
				return false
			end
			local side = Vector3.new(-d.Z, 0, d.X)
			local rp = rayPos()
			S.place(ray, S.face(rp, d) * CFrame.Angles(0, 0, math.sin(t * 7) * 0.3))
			if not st.free then
				pile[1].CFrame = CFrame.new(rp + side * 1.6)
				pile[2].CFrame = CFrame.new(rp - side * 1.6)
			end
			return t < 3.4
		end, 3.5)
		S.say(ray, "BZZ... CARICA!", c, 0.7)
		local P, side
		local function ends(ang)
			local v = CFrame.Angles(0, ang, 0):VectorToWorldSpace(side * 4.5 * sz)
			return P + UP * 2.5 + v, P + UP * 2.5 - v
		end
		S.seq({
			{ 0.25, function()
				if not u.alive then
					return
				end
				local e = S.enemy(u, 45)
				P = S.ground(e and G.pos(e) or S.front(u, 14, ps.aim))
				local dd = G.flatDir(G.pos(u), P)
				if dd.Magnitude > 0.1 then
					d = dd
				end
				side = Vector3.new(-d.Z, 0, d.X)
				st.free = true
				local A, B = ends(0)
				S.fly(pile[1], pile[1].Position, A, 0.4, 3)
				S.fly(pile[2], pile[2].Position, B, 0.4, 3)
				S.warn(P, 3.2, 1.25, c)
				S.show("ring", P + UP * 0.3, { c = c, r = 3.2, dur = 1.2 })
			end },
			-- l'arco crepita fra le pile
			{ 0.7, function()
				if not P then
					return
				end
				local acc = 0
				S.loop(function(dt, t)
					acc = acc + dt
					if acc > 0.15 and pile[1].Parent then
						acc = 0
						S.fx("bolt", { c = c, from = pile[1].Position, to = pile[2].Position })
					end
					return t < 0.75
				end, 0.8)
			end },
			{ 1.5, function()
				if not (P and u.alive) then
					return
				end
				local A, B = ends(0)
				S.fx("bolt", { big = true, c = YEL, from = A, to = B })
				S.show("label", P + UP * 6, { tx = "ZAC!", c = c, size = 1.3 })
				S.show("flash", P + UP * 2, { c = c, r = 12 })
				local n, list = S.hit(u, P, 3.2, 8 * k, { knock = 4, stun = 0.7, fx = item.fx, bag = bag })
				for i = 1, #list do
					S.status(list[i].u, "slow", 2, 1, u)
				end
				if n > 0 then
					S.say(P + UP * 4.5, "FORMICOLIO!", c, 0.8)
				end
			end },
			-- INVERTI: le pile girano attorno al nemico e si scambiano
			{ 1.8, function()
				if not (P and u.alive) then
					return
				end
				S.say(ray, "INVERTI!", c, 0.7)
				S.warn(P, 3.2, 0.75, c)
				S.anim(0.6, function(a)
					local A, B = ends(math.pi * S.ease.inOut(a))
					if pile[1].Parent then
						pile[1].CFrame = CFrame.new(A)
						pile[2].CFrame = CFrame.new(B)
					end
				end)
			end },
			{ 2.55, function()
				if not (P and u.alive) then
					return
				end
				local A, B = ends(math.pi)
				S.fx("bolt", { big = true, c = YEL, from = A, to = B })
				S.show("label", P + UP * 6, { tx = "ZAC ZAC!", c = c, size = 1.3 })
				S.show("sparkle", P + UP * 2, { c = YEL, n = 10 })
				S.hit(u, P, 3.2, 6 * k, { knock = 24, up = 10, fx = item.fx, bag = bag })
			end },
			-- le pile tornano a casa, la torpedine se ne va
			{ 2.9, function()
				for i = 1, 2 do
					if pile[i].Parent and ray.Parent then
						S.fly(pile[i], pile[i].Position, rayPos(), 0.3, 1, function()
							S.remove(pile[i])
						end)
					end
				end
				if ray.Parent then
					S.fade(ray, 0.5)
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
			run(ps, item)
		end,
	}
end
