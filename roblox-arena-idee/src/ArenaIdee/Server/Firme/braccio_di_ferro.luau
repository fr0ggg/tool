-- BRACCIO DI FERRO (stella R, melee): i colpi col guantone che sbattono a terra restano. Al primo colpo e
-- poi ogni quattro, accanto al nemico spunta da terra un TAVOLINO tondo con due avambracci giganti gia'
-- mano nella mano: il tuo rosso e quello grigio dello sfidante. "BRACCIO DI FERRO!": la barra FORZA si
-- riempie, le mani tremano di qua e di la' ("NNNGH!", "OOOH!" dal pubblico, il cerchio avvisa)... finche'
-- vinci tu e sbatti le mani giu' proprio dove sta lui: "SBAM!". Poi i coriandoli: "CAMPIONE!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local RED = Color3.fromRGB(215, 55, 50)
	local SKIN = Color3.fromRGB(235, 185, 140)
	local GREY = Color3.fromRGB(140, 140, 150)
	local WOOD = Color3.fromRGB(150, 100, 60)
	local ARM = 4.4
	local EX = 1.2
	local TOP = 3.2

	local function bar(p, a, b, w)
		local len = (b - a).Magnitude
		if len < 0.05 then
			return
		end
		p.Size = Vector3.new(w, w, len)
		p.CFrame = CFrame.lookAt((a + b) / 2, b)
	end

	local function contest(ps, item)
		local u = ps.unit
		local e = u and u.alive and u.root and S.enemy(u, 40)
		if not e then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local cR = item.colors[2] or RED
		local cS = item.colors[1] or SKIN
		local c = G.fxColor(item.fx, cR)
		local P = S.ground(G.pos(e))
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.1 then
			d = S.dir(u, ps.aim)
		end
		local side = Vector3.new(-d.Z, 0, d.X)
		-- il tavolo sta di lato: quando vinci, le mani cadono proprio dove sta lui
		local C = P + side * 3.2
		local Em, Er = C + side * EX, C - side * EX
		local L = 2.8
		local top = S.part({ shape = "Cylinder", size = Vector3.new(0.4, 4.6, 4.6), color = WOOD, mat = "Wood", life = L })
		local leg = S.part({ size = Vector3.new(0.8, TOP, 0.8), color = WOOD, mat = "Wood", life = L })
		local armM = S.part({ color = cR, mat = "Fabric", life = L })
		local armR = S.part({ color = GREY, mat = "Fabric", life = L })
		local elM = S.part({ shape = "Ball", size = Vector3.new(1.4, 1.4, 1.4), color = cR, life = L })
		local elR = S.part({ shape = "Ball", size = Vector3.new(1.4, 1.4, 1.4), color = GREY, life = L })
		local fist = S.part({ shape = "Ball", size = Vector3.new(1.9, 1.9, 1.9), color = cS, life = L })
		local hgt = math.sqrt(ARM * ARM - EX * EX)
		local st = { rise = 0, x = 0, amp = 0, phi = -1, on = true }
		S.loop(function(dt, t)
			if not (st.on and top.Parent) then
				return false
			end
			local sink = UP * (-5 * (1 - st.rise))
			local em, er = Em + sink + UP * TOP, Er + sink + UP * TOP
			local g
			if st.phi >= 0 then
				-- vittoria: la presa gira attorno al tuo gomito e cade dalla parte dello sfidante
				g = em + (UP * math.cos(st.phi) - side * math.sin(st.phi)) * ARM
			else
				g = C + sink + side * (st.x + math.sin(t * 9) * st.amp) + UP * (TOP + hgt)
			end
			top.CFrame = CFrame.new(C + sink + UP * TOP) * CFrame.Angles(0, 0, math.pi / 2)
			leg.CFrame = CFrame.new(C + sink + UP * TOP / 2)
			elM.CFrame = CFrame.new(em)
			elR.CFrame = CFrame.new(er)
			bar(armM, em, g, 1.2)
			bar(armR, er, g, 1.2)
			fist.CFrame = CFrame.new(g)
			return true
		end, L)
		S.anim(0.3, function(a)
			st.rise = S.ease.back(a)
		end)
		S.say(C + UP * 10, "BRACCIO DI FERRO!", cR, 0.9)
		S.show("meter", C + UP * 8, { tx = "FORZA", c = cR, dur = 1.2 })
		S.warn(P, 3.6, 1.45, c)
		S.anim(1.1, function(a)
			st.amp = 0.15 + 0.5 * a
			st.x = math.sin(a * math.pi * 3) * 0.4
		end)
		S.seq({
			{ 0.6, function()
				S.show("label", C + UP * 9, { tx = "NNNGH!", c = cS, size = 0.8 })
				S.show("glyphs", C + UP * 8, { tx = "°", c = Color3.fromRGB(150, 200, 255), n = 4, mode = "burst", r = 1.5 })
			end },
			{ 1.0, function()
				S.show("label", C + UP * 11, { tx = "OOOH!", c = Color3.new(1, 1, 1), size = 0.9 })
			end },
			{ 1.3, function()
				st.amp = 0
				local p0 = math.asin(EX / ARM)
				S.anim(0.15, function(a)
					st.phi = p0 + (1.42 - p0) * a * a
				end, function()
					if not u.alive then
						return
					end
					S.show("label", P + UP * 7, { tx = "SBAM!", c = cR, size = 1.5 })
					S.fx("crater", { pos = P, r = 3 })
					S.shake(P, 1)
					S.hit(u, P, 3.6, 10 * k, { knock = 12, stun = 1, fx = item.fx, bag = bag })
				end)
			end },
			{ 1.8, function()
				S.show("label", C + UP * 9, { tx = "CAMPIONE!", c = cR, size = 1.1 })
				S.show("confetti", C + UP * 6, { c = cR, c2 = cS, n = 14 })
			end },
			{ 2.3, function()
				st.on = false
				for _, p in ipairs({ top, leg, armM, armR, elM, elR, fist }) do
					S.fade(p, 0.4)
				end
			end },
		})
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 4 ~= 1 then
				return
			end
			G.after(0.1, function()
				contest(ps, item)
			end, "braccio_di_ferro")
		end,
	}
end
