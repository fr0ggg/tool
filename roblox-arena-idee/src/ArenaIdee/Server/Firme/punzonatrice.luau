-- PUNZONATRICE (stella T, trap): gli stampi d'acciaio che spuntano a ritmo restano. In piu' sotto il nemico si
-- srotola un grande FOGLIO di latta colorata e sopra arriva la testa della punzonatrice, che salta in tondo
-- attorno a lui stampando una LINEA TRATTEGGIATA di pallini: "TUNK TUNK TUNK TUNK...". Ogni pallino tranciato
-- salta su e resta a galleggiare in aria, fino a fare una corona di coriandoli (il cerchio tratteggiato e'
-- l'avviso). Quando il giro si chiude: "STACCA QUI!", il disco su cui sta il nemico salta fuori dal foglio
-- come una figurina pretranciata e lo sbalza in alto; poi ricade di piatto, "CLANG!", e la corona di pallini
-- piove giu' come una festa: "PERFETTO AL MILLIMETRO!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local STEEL = Color3.fromRGB(170, 175, 185)
	local YELLOW = Color3.fromRGB(250, 205, 40)
	local SHEET = Color3.fromRGB(80, 200, 190)
	local DOTS = { Color3.fromRGB(255, 90, 120), Color3.fromRGB(255, 210, 60), Color3.fromRGB(110, 200, 255), Color3.fromRGB(150, 230, 110) }
	local N = 12
	local R = 3.4

	local function go(rec, spot, u)
		local item = rec.item
		local k = S.mul(item)
		local cS = item.colors[1] or STEEL
		local cY = item.colors[2] or YELLOW
		local c = G.fxColor(item.fx, cY)
		local e = S.enemy(u, 55)
		local P = S.ground(e and G.pos(e) or spot)
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.1 then
			d = Vector3.new(0, 0, -1)
		end
		local L = 4.2
		local FLAT = CFrame.Angles(0, 0, math.pi / 2)
		local sheet = S.part({ shape = "Cylinder", size = Vector3.new(0.15, 1, 1), color = SHEET, mat = "Metal", life = L })
		local disc = S.part({ shape = "Cylinder", size = Vector3.new(0.2, R * 2 - 0.4, R * 2 - 0.4), color = SHEET:Lerp(Color3.new(1, 1, 1), 0.3), mat = "Metal", transp = 1, life = L })
		local head = S.part({ size = Vector3.new(1.6, 1.8, 1.6), color = cY, mat = "Metal", life = L })
		local pin = S.part({ shape = "Cylinder", size = Vector3.new(1.2, 0.6, 0.6), color = cS, mat = "Metal", life = L })
		-- grow = foglio che si srotola, ang = dove sta la testa, punch = pistone giu', flip = disco che salta
		local st = { grow = 0, ang = 0, punch = 0, hy = 8, flip = 0, fy = 0, dot = false }
		S.loop(function(dt, t)
			if not sheet.Parent or st.dead then
				return false
			end
			local s = 1 + st.grow * 13
			sheet.Size = Vector3.new(0.15, s, s)
			sheet.CFrame = CFrame.new(P + UP * 0.1) * FLAT
			local hp = P + Vector3.new(math.cos(st.ang), 0, math.sin(st.ang)) * R
			head.CFrame = CFrame.new(hp + UP * (st.hy + 2.6 - st.punch * 0.6))
			pin.CFrame = CFrame.new(hp + UP * (st.hy + 1.3 - st.punch * 1.1)) * FLAT
			if st.dot then
				disc.Transparency = 0
				disc.CFrame = CFrame.new(P + UP * (0.25 + st.fy)) * CFrame.fromAxisAngle(d, st.flip) * FLAT
			end
			return S.alive(rec)
		end, L)
		S.anim(0.35, function(a)
			st.grow = S.ease.out(a)
			st.hy = 8 * (1 - a)
		end)
		S.say(P + UP * 6, "SFRRRR!", SHEET, 0.5)
		local dots = {}
		S.seq({
			{ 0.4, function()
				S.warn(P, R, 1.85, c)
			end },
		})
		for i = 1, N do
			G.after(0.45 + i * 0.1, function()
				if not S.alive(rec) then
					return
				end
				st.ang = (i / N) * math.pi * 2
				S.anim(0.1, function(a)
					st.punch = math.sin(a * math.pi)
				end)
				local p = P + Vector3.new(math.cos(st.ang), 0, math.sin(st.ang)) * R
				local hole = S.part({ shape = "Cylinder", size = Vector3.new(0.2, 0.7, 0.7), color = Color3.fromRGB(40, 40, 45), life = 2.6 - i * 0.1, cf = CFrame.new(p + UP * 0.2) * FLAT })
				local dot = S.part({ shape = "Cylinder", size = Vector3.new(0.15, 0.7, 0.7), color = DOTS[(i % 4) + 1], life = L, cf = CFrame.new(p + UP * 0.25) * FLAT })
				dots[i] = dot
				S.fly(dot, p + UP * 0.25, p + UP * 6 + (p - P).Unit * 0.8, 0.3, 1)
				if i % 3 == 1 then
					S.show("label", p + UP * 3, { tx = "TUNK!", c = cS, size = 0.6 })
				end
				if hole then
					S.fade(hole, 0.3)
				end
			end, "punzonatrice tunk")
		end
		S.seq({
			{ 1.75, function()
				st.dot = true
				S.anim(0.4, function(a)
					st.hy = 8 * a
				end)
				S.say(P + UP * 7, "STACCA QUI!", cY, 0.7)
			end },
			{ 2.25, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				S.anim(0.5, function(a)
					st.fy = 5 * math.sin(a * math.pi)
					st.flip = a * math.pi
				end)
				S.show("label", P + UP * 6, { tx = "STAC!", c = SHEET, size = 1.2 })
				S.hit(u, P, R, 10 * k, { knock = 4, up = 30, fx = item.fx, bag = rec })
				S.warn(P, R + 1.2, 0.6, c)
			end },
			{ 2.85, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				S.show("label", P + UP * 5, { tx = "CLANG!", c = cS, size = 1.1 })
				S.fx("thud", { pos = P, r = R + 1 })
				S.hit(u, P, R + 1.2, 5 * k, { knock = 26, stun = 0.4, fx = item.fx, bag = rec })
				S.show("confetti", P + UP * 6, { c = DOTS[1], c2 = DOTS[3], n = 24, r = 5 })
				for i = 1, N do
					local dot = dots[i]
					if dot and dot.Parent then
						local p = dot.Position
						S.fly(dot, p, S.ground(p + (p - P).Unit * 2) + UP * 0.2, 0.5, 0.5)
					end
				end
			end },
			{ 3.2, function()
				S.say(P + UP * 6, "PERFETTO AL MILLIMETRO!", cY, 0.8)
			end },
			{ 3.7, function()
				st.dead = true
				S.fade(sheet, 0.3)
				S.fade(disc, 0.3)
				S.fade(head, 0.3)
				S.fade(pin, 0.3)
				for i = 1, N do
					if dots[i] then
						S.fade(dots[i], 0.3)
					end
				end
			end },
		})
	end

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			rec.life = 4.5
			rec.expires = G.now() + 4.5
			local u = S.owner(rec)
			if not (u and u.alive) then
				return
			end
			pcall(S.base, u, rec.item, { pos = spot }, rec.ps)
			G.after(0.25, function()
				if S.alive(rec) and u.alive and u.root then
					go(rec, spot, u)
				end
			end, "punzonatrice")
		end,
	}
end
