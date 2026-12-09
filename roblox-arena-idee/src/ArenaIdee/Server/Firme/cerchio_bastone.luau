-- CERCHIO COL BASTONE (stella O, throw): spingi il cerchio e lui rotola dritto sugli stinchi, come sempre.
-- Al primo lancio e poi ogni quattro parte anche il CERCHIO GRANDE: arriva rotolando e gira attorno al
-- nemico a spirale, sempre piu' stretto e sempre piu' storto, "WOBBLE... WOBBLE...", come una moneta che
-- sta per fermarsi (il cerchio a terra avvisa). Poi si affloscia giu' attorno a lui: "CLANG! CENTRO!",
-- e lo tiene fermo. Il bastoncino batte due colpetti sul bordo, "TIN! TIN!"... e il cerchio suona come
-- una campana: "DIIIN!", un'onda che lo sbalza via.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local N = 12
	local R = 2.6
	local count = setmetatable({}, { __mode = "k" })

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			local u = S.owner(rec)
			local item = rec.item
			rec.life = 1
			rec.expires = G.now() + 1
			if not (u and u.alive and u.root) then
				return
			end
			pcall(S.base, u, item, { pos = spot }, rec.ps)
			local ps = rec.ps or u
			count[ps] = (count[ps] or 0) + 1
			if count[ps] % 4 ~= 1 then
				return
			end
			rec.life = 3.3
			rec.expires = G.now() + 3.3
			local k = S.mul(item)
			local cW = item.colors[1] or Color3.fromRGB(190, 140, 80)
			local cR = item.colors[2] or Color3.fromRGB(220, 50, 50)
			local c = G.fxColor(item.fx, Color3.fromRGB(255, 210, 80))
			local L = 3
			G.after(0.2, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local e = S.enemy(u, 55)
				local P = S.ground(e and G.pos(e) or spot)
				local O = S.ground(G.pos(u)) + dir * 2
				local seg = {}
				for i = 1, N do
					seg[i] = S.part({ size = Vector3.new(2 * math.pi * R / N * 1.05, 0.3, 0.35), color = (i % 3 == 0) and cR or cW, mat = "Wood", life = L })
				end
				local stick = S.part({ shape = "Cylinder", size = Vector3.new(4, 0.25, 0.25), color = cW, mat = "Wood", transp = 1, life = L })
				local st = { c = O, n = Vector3.new(-dir.Z, 0, dir.X), tilt = 0, spin = 0, lift = 0 }
				S.loop(function(dt)
					if not seg[1].Parent then
						return false
					end
					local h = R * math.cos(st.tilt) + 0.2 + st.lift
					local cf = CFrame.lookAt(st.c + UP * h, st.c + UP * h + st.n) * CFrame.Angles(st.tilt, 0, 0) * CFrame.Angles(0, 0, st.spin)
					for i = 1, N do
						seg[i].CFrame = cf * CFrame.Angles(0, 0, i / N * math.pi * 2) * CFrame.new(0, R, 0)
					end
					return true
				end, L)
				-- rotola fino al bordo della spirale
				local d = G.flatDir(O, P)
				if d.Magnitude < 0.1 then
					d = dir
				end
				local side = Vector3.new(-d.Z, 0, d.X)
				local start = P - d * 6
				st.n = side
				S.anim(0.5, function(a, dt)
					st.c = O:Lerp(start, a)
					st.spin = st.spin - dt * 12
				end, function()
					if not (S.alive(rec) and u.alive) then
						return
					end
					S.say(P + UP * 7, "WOBBLE... WOBBLE...", cW, 0.9)
					local th0 = math.atan2(-d.Z, -d.X)
					S.anim(1, function(a, dt)
						local th = th0 + a * math.pi * 4
						local rr = 6 * (1 - a)
						st.c = P + Vector3.new(math.cos(th), 0, math.sin(th)) * rr
						local v = Vector3.new(-math.sin(th), 0, math.cos(th))
						st.n = Vector3.new(-v.Z, 0, v.X)
						st.tilt = a * a * math.pi / 2
						st.spin = st.spin - dt * 10 * (1 - a)
					end, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						st.c = P
						S.show("label", P + UP * 5, { tx = "CLANG! CENTRO!", c = cR, size = 1.1 })
						S.hit(u, P, 3.2, 4 * k, { knock = 0, stun = 0.8, fx = item.fx, bag = rec })
						S.fx("thud", { pos = P, r = 3 })
					end)
				end)
				G.after(0.7, function()
					if S.alive(rec) and u.alive then
						S.warn(P, 3.2, 0.8, c)
					end
				end, "cerchio avviso")
				-- il bastoncino batte sul bordo: TIN! TIN!... DIIIN!
				G.after(1.6, function()
					if not (S.alive(rec) and u.alive) then
						return
					end
					S.warn(P, 4.5, 0.7, Color3.fromRGB(255, 70, 50))
					stick.Transparency = 0
					local rim = P + side * R + UP * 0.4
					for j = 1, 2 do
						G.after(0.05 + (j - 1) * 0.25, function()
							S.anim(0.2, function(a)
								local lift = math.sin(a * math.pi) * 0.8
								stick.CFrame = CFrame.lookAt(rim + UP * (2 + lift) + side * 1.2, rim) * CFrame.new(0, 0, -1.2) * CFrame.Angles(0, math.pi / 2, 0)
							end)
							S.say(rim + UP * 3, "TIN!", cW, 0.3)
						end, "cerchio tin")
					end
				end, "cerchio bastone")
				G.after(2.3, function()
					if not (S.alive(rec) and u.alive) then
						return
					end
					S.show("label", P + UP * 6, { tx = "DIIIN!", c = c, size = 1.4 })
					S.show("ring", P + UP, { c = c, n = 3, r = 5 })
					local _, list = S.hit(u, P, 4.5, 6 * k, { knock = 18, up = 6, fx = item.fx, bag = rec })
					for i = 1, #(list or {}) do
						S.status(list[i].u, "confuse", 1, 1, u)
					end
					S.anim(0.6, function(a)
						st.lift = a * 4
						st.spin = a * 6
					end)
					for i = 1, N do
						S.fade(seg[i], 0.6)
					end
					S.fade(stick, 0.3)
				end, "cerchio din")
			end, "cerchio grande")
		end,
	}
end
