-- OKONOMIYAKI (stella S, throw): la frittella che vola in curva e schizza salsa resta. In piu' sotto il
-- nemico atterra un OKONOMIYAKI gigante, tondo come una pista da ballo: "PLAF!". Sul bordo si alzano otto
-- fiocchi leggeri e cominciano a ballare in girotondo, ondeggiando sempre piu' veloci: "BALLANO!" (il bordo
-- e il cerchio sono l'avviso). Poi "TUTTI IN CENTRO!": i fiocchi corrono verso di lui, si scontrano in uno
-- sbuffo che lo lancia in aria tutto confuso e ricadono svolazzando: "CHE SPETTACOLO!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local CAKE = Color3.fromRGB(200, 140, 70)
	local SAUCE = Color3.fromRGB(110, 60, 35)
	local FLAKE = Color3.fromRGB(240, 190, 160)
	local GREEN = Color3.fromRGB(90, 160, 60)
	local NF = 8
	local R = 5

	-- niente salsa bollente: si tolgono solo le bruciature, gli altri effetti contano ancora
	local function cool(fx)
		local o = {}
		for name, v in pairs(fx or {}) do
			if name ~= "fire" then
				o[name] = v
			end
		end
		return o
	end

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			rec.life = 4
			rec.expires = G.now() + 4
			local u = S.owner(rec)
			if not (u and u.alive and u.root) then
				return
			end
			local item = rec.item
			pcall(S.base, u, item, { pos = spot }, rec.ps)
			G.after(0.2, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local k = S.mul(item)
				local fx = cool(item.fx)
				local cC = item.colors[1] or CAKE
				local cS = item.colors[2] or SAUCE
				local c = G.fxColor(fx, item.colors[3] or GREEN)
				local e = S.enemy(u, 55)
				local P = S.ground(e and G.pos(e) or spot)
				local L = 3.6
				local flat = CFrame.Angles(0, 0, math.pi / 2)
				local cake = S.part({ shape = "Cylinder", size = Vector3.new(0.8, R * 2, R * 2), color = cC, life = L })
				local top = S.part({ shape = "Cylinder", size = Vector3.new(0.82, R * 1.7, R * 1.7), color = cS, life = L })
				local flakes = {}
				for i = 1, NF do
					flakes[i] = S.part({ size = Vector3.new(1.1, 0.1, 0.1), color = FLAKE, life = L })
				end
				-- y = quota del disco, rad = raggio del girotondo, h = altezza dei fiocchi, sp = velocita'
				local st = { y = 8, rad = R - 0.8, h = 0.1, sp = 1, ang = 0, lift = 0 }
				local from = S.ground(G.pos(u))
				S.loop(function(dt, t)
					if not cake.Parent then
						return false
					end
					local cp = st.disc or P
					cake.CFrame = CFrame.new(cp + UP * (0.4 + st.y)) * flat
					top.CFrame = CFrame.new(cp + UP * (0.45 + st.y)) * flat
					st.ang = st.ang + dt * st.sp
					for i = 1, NF do
						local a = st.ang + i * math.pi * 2 / NF
						local wave = math.sin(t * 8 * st.sp * 0.4 + i) * 0.5
						local p = P + Vector3.new(math.cos(a), 0, math.sin(a)) * st.rad + UP * (1.3 + st.y + st.lift + wave * st.h * 0.4)
						flakes[i].Size = Vector3.new(1.1, math.max(0.1, 1.6 * st.h), 0.1)
						flakes[i].CFrame = CFrame.lookAt(p, P + UP * p.Y) * CFrame.Angles(0, 0, wave)
					end
					return S.alive(rec)
				end, L)
				S.anim(0.35, function(a)
					st.disc = from:Lerp(P, a)
					st.y = 6 * math.sin(a * math.pi) + 0.01
				end, function()
					st.disc = nil
					st.y = 0
					S.show("label", P + UP * 4, { tx = "PLAF!", c = cC, size = 0.9 })
				end)
				S.warn(P, R, 1.5, c)
				S.seq({
					{ 0.4, function()
						S.anim(0.3, function(a)
							st.h = a
						end)
						S.say(P + UP * 6, "BALLANO!", FLAKE, 0.8)
						S.show("glyphs", P + UP * 2, { tx = "LA", c = FLAKE, mode = "orbit", n = 6, r = R, dur = 1.2 })
						S.anim(1.1, function(a)
							st.sp = 1 + 7 * a
						end)
					end },
					{ 1.5, function()
						S.say(P + UP * 6, "TUTTI IN CENTRO!", c, 0.6)
						S.anim(0.25, function(a)
							st.rad = (R - 0.8) * (1 - a)
						end)
					end },
					{ 1.75, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.show("smoke", P + UP * 2, { c = FLAKE, n = 8 })
						S.show("label", P + UP * 6, { tx = "PUFF!", c = FLAKE, size = 1.3 })
						local _, list = S.hit(u, P, R, 10 * k, { knock = 6, up = 26, fx = fx, bag = rec })
						for i = 1, #(list or {}) do
							S.status(list[i].u, "confuse", 1.2)
						end
						S.anim(1.1, function(a)
							st.rad = 4 * math.sin(a * math.pi * 0.5)
							st.lift = 7 * math.sin(a * math.pi)
							st.sp = 3
						end)
					end },
					{ 2.6, function()
						S.say(P + UP * 6, "CHE SPETTACOLO!", cC, 0.7)
					end },
					{ 3.1, function()
						S.fade(cake, 0.35)
						S.fade(top, 0.35)
						for i = 1, NF do
							S.fade(flakes[i], 0.3)
						end
					end },
				})
			end, "okonomiyaki")
		end,
	}
end
