-- POLENA (stella I, scudo): la statua di prua si mette davanti a te e incassa i colpi come sempre. In piu'
-- accanto a te spunta da terra una prua di legno con un'altra polena in punta ("CRIIIC..."). Per terra si
-- segnano le due scie di schiuma fino al nemico: "A TUTTA PRUA!", la prua fende il prato come il mare e
-- travolge chi c'e'. Arrivata in fondo la polena fa l'inchino e dalla prua cade uno scroscio d'acqua.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local WOOD = Color3.fromRGB(150, 100, 55)
	local FOAM = Color3.fromRGB(230, 250, 255)
	local SEA = Color3.fromRGB(60, 150, 220)

	local function run(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local c = G.fxColor(item.fx, SEA)
		local wood = item.colors[1] or WOOD
		local st = { pos = nil, sink = 3.5, bow = 0 }
		local d = S.dir(u, ps.aim)
		local keel = S.part({ size = Vector3.new(2.6, 2.4, 7), color = wood, mat = "Wood", life = 3.5 })
		local mast = S.part({ shape = "Cylinder", size = Vector3.new(5, 0.5, 0.5), color = wood, mat = "Wood", life = 3.5 })
		local statue = S.model(item, { height = 3 })
		S.remove(statue, 3.5)
		local function put()
			if not (keel.Parent and st.pos) then
				return
			end
			local base = S.face(st.pos + UP * (1.2 - st.sink), d)
			keel.CFrame = base
			mast.CFrame = base * CFrame.new(0, 1.2, -4.5) * CFrame.Angles(0, math.rad(90), math.rad(25))
			if statue.Parent then
				S.place(statue, base * CFrame.new(0, 2.4, -4) * CFrame.Angles(-0.35 - st.bow, 0, 0))
			end
		end
		local A, P, B
		S.seq({
			-- la prua spunta da terra accanto a te, le scie segnano la rotta
			{ 0.2, function()
				if not u.alive then
					return
				end
				local e = S.enemy(u, 45)
				P = S.ground(e and G.pos(e) or S.front(u, 14, ps.aim))
				local dd = G.flatDir(G.pos(u), P)
				if dd.Magnitude > 0.1 then
					d = dd
				end
				local side = Vector3.new(-d.Z, 0, d.X)
				A = S.ground(G.pos(u) + side * 4)
				B = P + d * 2
				st.pos = A
				S.fx("uproot", { pos = A, r = 3 })
				S.say(A + UP * 6, "CRIIIC...", wood, 0.7)
				S.anim(0.45, function(a)
					st.sink = 3.5 * (1 - S.ease.back(a))
					put()
				end)
				local len = (B - A).Magnitude
				local s2 = Vector3.new(-d.Z, 0, d.X)
				for i = -1, 1, 2 do
					S.part({ size = Vector3.new(0.3, 0.1, len), color = FOAM, neon = true, life = 1.5,
						cf = CFrame.lookAt((A + B) / 2 + s2 * 1.8 * i + UP * 0.08, B + s2 * 1.8 * i + UP * 0.08) })
				end
				S.warn(P, 3.5, 1.1, c)
			end },
			-- A TUTTA PRUA
			{ 1.0, function()
				if not (A and u.alive and keel.Parent) then
					return
				end
				S.show("label", A + UP * 7, { tx = "A TUTTA PRUA!", c = FOAM, size = 1.2 })
				local seen, last, puff = {}, nil, 0
				S.anim(0.55, function(a)
					st.pos = A:Lerp(B, S.ease.inOut(a))
					put()
					local tip = st.pos + d * 4 + UP * 1.5
					if last then
						S.sweep(u, last, tip, 2.6, 9 * k, { knock = 30, up = 8, fx = item.fx, bag = bag }, seen)
					end
					last = tip
					if a > puff then
						puff = puff + 0.25
						S.show("smoke", st.pos + d * 3, { c = FOAM, n = 2 })
					end
				end)
			end },
			-- l'inchino e lo scroscio
			{ 1.6, function()
				if not (B and u.alive and keel.Parent) then
					return
				end
				S.say(statue, "INCHINO!", FOAM, 0.7)
				S.anim(0.3, function(a)
					st.bow = 0.6 * a
					put()
				end)
				S.warn(B + d * 3, 4, 0.6, c)
			end },
			{ 2.2, function()
				if not (B and u.alive) then
					return
				end
				local at = B + d * 3
				S.fx("geyser", { c = c, pos = at, r = 4 })
				S.show("label", at + UP * 5, { tx = "SCROSCIO!", c = c, size = 1 })
				S.hit(u, at, 4, 5 * k, { knock = 22, slow = 1.5, fx = item.fx, bag = bag })
			end },
			{ 2.6, function()
				if keel.Parent then
					S.anim(0.7, function(a)
						st.sink = 4 * a
						st.bow = 0.6 * (1 - a)
						put()
					end)
					S.fx("uproot", { pos = st.pos, r = 3 })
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
