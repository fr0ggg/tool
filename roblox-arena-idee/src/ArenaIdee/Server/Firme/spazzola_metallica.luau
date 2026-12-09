-- SPAZZOLA METALLICA (stella T, melee): le grattate che tolgono ruggine e vernice restano. Al primo colpo e
-- poi ogni quattro accanto al nemico spunta un vecchio CARTELLO tutto arrugginito: "CHE RUGGINE!". Arriva
-- la spazzola gigante e lo strofina avanti e indietro, "SCRUB! SCRUB!": le scaglie arancioni volano addosso
-- al nemico (il cerchio e' l'avviso) e sotto la ruggine compare la scritta, una lettera alla volta:
-- "S...", "SPI...", "SPINGI!". Il cartello ora brilla come uno specchio, "BLING!", e fa quello che c'e'
-- scritto: gira sul suo palo come una porta e lo spinge via: "SPINTA!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local RUST = Color3.fromRGB(170, 85, 40)
	local FLAKE = Color3.fromRGB(215, 120, 50)
	local SHINE = Color3.fromRGB(225, 230, 240)
	local WOOD = Color3.fromRGB(165, 115, 70)
	local WIRE = Color3.fromRGB(150, 155, 165)
	local POST = Color3.fromRGB(80, 85, 95)

	local function go(ps, item, w)
		local u = ps.unit
		local e = u and u.alive and u.root and S.enemy(u, 40)
		if not e then
			return
		end
		w.brushT = G.now() + 3.4
		local k = S.mul(item)
		local bag = { item = item }
		local cW = item.colors[1] or WOOD
		local cB = item.colors[2] or WIRE
		local c = G.fxColor(item.fx, FLAKE)
		local U = G.pos(u)
		local P = S.ground(G.pos(e))
		local d = G.flatDir(U, P)
		if d.Magnitude < 0.1 then
			d = S.dir(u, ps.aim)
		end
		local side = Vector3.new(-d.Z, 0, d.X)
		local Pp = S.ground(P + side * 4.8)
		local L = 3.4
		local post = S.part({ shape = "Cylinder", size = Vector3.new(7, 0.6, 0.6), color = POST, mat = "Metal", life = L })
		local plate = S.part({ size = Vector3.new(4.2, 2.8, 0.25), color = RUST, mat = "CorrodedMetal", life = L })
		local spots = {}
		for i = 1, 3 do
			spots[i] = S.part({ size = Vector3.new(1.1, 0.9, 0.1), color = FLAKE, mat = "CorrodedMetal", life = L })
		end
		local handle = S.part({ size = Vector3.new(3.6, 0.9, 1.2), color = cW, mat = "Wood", life = L })
		local bristle = S.part({ size = Vector3.new(3.2, 0.7, 1), color = cB, mat = "DiamondPlate", life = L })
		-- rise = cartello fuori da terra, sw = rotazione del cartello sul palo, br = spazzola (0 via .. 1 sul cartello)
		local st = { rise = 0, sw = 0, br = 0, x = 0 }
		local home = U + UP * 4 + side * 2
		S.loop(function(dt, t)
			if not plate.Parent then
				return false
			end
			local y = -6 * (1 - st.rise)
			post.CFrame = CFrame.new(Pp + UP * (3.5 + y)) * CFrame.Angles(0, 0, math.pi / 2)
			local Hc = CFrame.lookAt(Pp + UP * (5 + y), Pp + UP * (5 + y) - d) * CFrame.Angles(0, -st.sw, 0)
			local Pc = Hc * CFrame.new(2.4, 0, 0)
			plate.CFrame = Pc
			for i = 1, 3 do
				spots[i].CFrame = Pc * CFrame.new((i - 2) * 1.3, (i % 2 == 0) and 0.5 or -0.4, -0.15)
			end
			local face = Pc * CFrame.new(st.x, 0, -0.9)
			local hp = home:Lerp(face.Position, st.br)
			local B = CFrame.lookAt(hp, hp - d) * CFrame.Angles(math.pi / 2, 0, 0)
			bristle.CFrame = B
			handle.CFrame = B * CFrame.new(0, -0.8, 0)
			return u.alive
		end, L)
		S.anim(0.3, function(a)
			st.rise = S.ease.back(a)
		end)
		S.say(Pp + UP * 8, "CHE RUGGINE!", RUST, 0.6)
		S.warn(P, 3.6, 0.85, c)
		S.anim(0.3, function(a)
			st.br = S.ease.out(a)
		end)
		S.anim(1.3, function(a)
			st.x = math.sin(a * math.pi * 8) * 1.4
		end)
		local function scrub(t0, n, tx)
			G.after(t0, function()
				if not u.alive then
					return
				end
				S.fade(spots[n], 0.2)
				S.show("props", plate.Position - d * 0.5, { c = FLAKE, c2 = RUST, mode = "wedge", n = 6, r = 2 })
				S.show("label", P + UP * 5, { tx = "SCRUB!", c = FLAKE, size = 0.9 })
				S.hit(u, P, 3.6, 3 * k, { knock = 2, slow = 1, fx = item.fx, bag = bag })
				S.say(plate, tx, POST, 0.4)
			end, "spazzola scrub")
		end
		scrub(0.85, 1, "S...")
		G.after(0.9, function()
			S.warn(P, 3.6, 0.55, c)
		end, "spazzola avviso")
		scrub(1.45, 2, "SPI...")
		S.seq({
			{ 1.6, function()
				S.fade(spots[3], 0.2)
				plate.Color = SHINE
				plate.Material = Enum.Material.Foil
				S.show("sparkle", plate.Position - d * 0.5, { c = SHINE, n = 10 })
				S.show("label", plate.Position + UP * 3, { tx = "BLING!", c = SHINE, size = 1 })
				S.say(plate, "SPINGI!", POST, 0.7)
				S.warn(P, 4.2, 0.75, c)
				S.anim(0.25, function(a)
					st.br = 1 - a
				end)
			end },
			{ 2.35, function()
				if not u.alive then
					return
				end
				S.anim(0.25, function(a)
					st.sw = S.ease.out(a) * 1.7
				end)
				S.show("label", P + UP * 6, { tx = "SPINTA!", c = SHINE, size = 1.3 })
				S.hit(u, P, 4.2, 7 * k, { knock = 30, up = 8, fx = item.fx, bag = bag })
			end },
			{ 2.9, function()
				for _, p in ipairs({ post, plate, handle, bristle, spots[1], spots[2], spots[3] }) do
					S.fade(p, 0.3)
				end
			end },
		})
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 4 ~= 1 or G.now() < (w.brushT or 0) then
				return
			end
			go(ps, item, w)
		end,
	}
end
