-- ASPIRABRICIOLE (stella N, force): il risucchio a cono resta. Al primo uso e poi ogni tre, da te al nemico
-- compare una SCIA DI BRICIOLE di biscotto: "CHI HA FATTO LE BRICIOLE?". L'aspirabriciole ti salta di mano
-- e corre lungo la scia slurpandole una a una, "SLURP! SLURP!", travolgendo chi c'e' sopra, mentre il suo
-- serbatoio trasparente si riempie. Arrivato dal nemico e' pieno zeppo: trema "PIENO!" (il cerchio avvisa)
-- e "PUFF!": il serbatoio salta via e tutte le briciole gli esplodono addosso.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local CRUMB = Color3.fromRGB(205, 150, 80)
	local GLASS = Color3.fromRGB(200, 230, 255)
	local N = 7

	local function crumbs(ps, item, w)
		local u = ps.unit
		local e = u and u.alive and S.enemy(u, 45)
		if not (e and u.root) then
			return
		end
		w.briciolaT = G.now() + 2.8
		local k = S.mul(item)
		local bag = { item = item }
		local cR = item.colors[1] or Color3.fromRGB(220, 50, 50)
		local cG = item.colors[2] or Color3.fromRGB(140, 140, 150)
		local c = G.fxColor(item.fx, CRUMB)
		local P = S.ground(G.pos(e))
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.1 then
			d = S.dir(u, ps.aim)
		end
		local side = Vector3.new(-d.Z, 0, d.X)
		local A = S.ground(G.pos(u) + d * 3)
		local stop = P - d * 2
		local L = 2.8
		local list = {}
		for i = 1, N do
			local f = (i - 1) / (N - 1)
			local cp = A:Lerp(stop, f) + side * math.sin(i * 2.1) * 0.9 + UP * 0.25
			list[i] = S.part({ size = Vector3.new(0.6, 0.45, 0.6) * (0.8 + f * 0.6), cf = CFrame.new(cp) * CFrame.Angles(0, i, 0.3), color = CRUMB, life = L })
		end
		local body = S.part({ shape = "Cylinder", size = Vector3.new(2.4, 1.2, 1.2), color = cR, life = L })
		local mouth = S.part({ size = Vector3.new(1, 0.5, 1.2), color = cG, life = L })
		local tankP = S.part({ shape = "Ball", size = Vector3.new(1.5, 1.5, 1.5), color = GLASS, transp = 0.55, mat = "Glass", life = L })
		local fill = S.part({ shape = "Ball", size = Vector3.new(0.2, 0.2, 0.2), color = CRUMB, life = L })
		-- pos = muso; full = riempimento (0..1); shake = tremarella
		local st = { pos = G.pos(u) + UP * 2, full = 0, shake = 0, done = false }
		S.loop(function(dt, t)
			if st.done or not body.Parent then
				return false
			end
			local j = Vector3.new(math.sin(t * 50), 0, math.cos(t * 43)) * 0.15 * st.shake
			local cf = CFrame.lookAt(st.pos + j, st.pos + j + d) * CFrame.Angles(0.25, 0, 0)
			mouth.CFrame = cf * CFrame.new(0, -0.2, -0.3)
			body.CFrame = cf * CFrame.new(0, 0.3, 1.5) * CFrame.Angles(0, math.pi / 2, 0)
			tankP.CFrame = cf * CFrame.new(0, 0.5, 3.1)
			local s = 0.2 + 1.2 * st.full
			fill.Size = Vector3.new(s, s, s)
			fill.CFrame = cf * CFrame.new(0, 0.5 - (1.2 - s) * 0.4, 3.1)
			return true
		end, L)
		S.say(A + UP * 5, "CHI HA FATTO LE BRICIOLE?", CRUMB, 0.8)
		local len = (stop - A).Magnitude
		local lane = S.part({ size = Vector3.new(3, 0.12, math.max(1, len)), cf = CFrame.lookAt((A + stop) / 2 + UP * 0.1, stop + UP * 0.1), color = c, neon = true, transp = 0.6, life = 1.3 })
		local p0 = st.pos
		S.anim(0.3, function(a)
			st.pos = p0:Lerp(A + UP * 0.8, a) + UP * 2 * math.sin(a * math.pi)
		end)
		S.seq({
			{ 0.7, function()
				if not (u.alive and body.Parent) then
					return
				end
				S.fade(lane, 0.4)
				S.show("label", A + UP * 4, { tx = "VRRRR!", c = cR, size = 0.8 })
				local seen = {}
				local prev = st.pos
				local eaten = 0
				S.anim(0.75, function(a)
					local cur = A:Lerp(stop, a) + UP * 0.8
					st.pos = cur
					st.full = a
					S.sweep(u, prev, cur, 2.2, 3 * k, { knock = 4, slow = 1, fx = item.fx, bag = bag }, seen)
					prev = cur
					local want = math.floor(a * N + 0.5)
					while eaten < want do
						eaten = eaten + 1
						local cb = list[eaten]
						if cb and cb.Parent then
							S.fly(cb, cb.Position, cur + UP * 0.3, 0.12, 0.5, function()
								S.remove(cb)
							end)
						end
						if eaten % 3 == 1 then
							S.show("label", cur + UP * 3, { tx = "SLURP!", c = CRUMB, size = 0.6 })
						end
					end
				end)
			end },
			{ 1.45, function()
				if not (u.alive and body.Parent) then
					return
				end
				st.shake = 1
				S.say(tankP, "PIENO!", cR, 0.6)
				S.warn(P, 5, 0.65, c)
			end },
			{ 2.1, function()
				if not (u.alive and body.Parent) then
					return
				end
				st.done = true
				S.show("label", P + UP * 7, { tx = "PUFF!", c = CRUMB, size = 1.4 })
				S.show("props", P + UP * 2, { c = CRUMB, n = 14, mode = "cube", size = 0.45 })
				S.show("smoke", P + UP, { c = CRUMB, n = 6 })
				S.hit(u, P, 5, 8 * k, { knock = 20, up = 8, slow = 1.5, fx = item.fx, bag = bag })
				S.fly(tankP, tankP.Position, tankP.Position + UP * 8 + side * 3, 0.6, 2)
				S.fade(tankP, 0.6)
				S.remove(fill)
				S.fade(body, 0.5)
				S.fade(mouth, 0.5)
			end },
		})
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 3 ~= 1 or G.now() < (w.briciolaT or 0) then
				return
			end
			crumbs(ps, item, w)
		end,
	}
end
