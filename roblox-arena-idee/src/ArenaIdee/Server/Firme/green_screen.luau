-- GREEN SCREEN (stella M, buff): ti metti davanti al telo verde e sparisci, come sempre. In piu' un
-- secondo telo verde si srotola alle spalle del nemico: "SI GIRA! EFFETTI IN POST-PRODUZIONE...". Sul
-- telo compare la barra "EFFETTO" che si carica e dal cielo arriva un METEORITE finto di polistirolo,
-- tutto crateri (il cerchio e' l'avviso): "TONF!". Poi il telo si stacca dal suo telaio e cade in avanti
-- addosso al nemico come una coperta verde: "TELO GIU'! ...DA RIFARE!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local FRAME = Color3.fromRGB(60, 60, 65)
	local ROCK = Color3.fromRGB(150, 110, 90)
	local CRATER = Color3.fromRGB(100, 70, 60)

	local function shoot(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local e = S.enemy(u, 45)
		if not e then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local cG = item.colors[1] or Color3.fromRGB(40, 200, 70)
		local cN = item.colors[2] or Color3.fromRGB(90, 255, 110)
		local c = G.fxColor(item.fx, cN)
		local P = S.ground(G.pos(e))
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.1 then
			d = S.dir(u)
		end
		local side = Vector3.new(-d.Z, 0, d.X)
		local B = P + d * 4
		local L = 3.8
		local poleA = S.part({ size = Vector3.new(0.4, 9, 0.4), color = FRAME, mat = "Metal", life = L, cf = CFrame.new(B + side * 4.5 + UP * 4.5) })
		local poleB = S.part({ size = Vector3.new(0.4, 9, 0.4), color = FRAME, mat = "Metal", life = L, cf = CFrame.new(B - side * 4.5 + UP * 4.5) })
		local bar = S.part({ size = Vector3.new(9.4, 0.4, 0.4), color = FRAME, mat = "Metal", life = L, cf = CFrame.lookAt(B + UP * 9, B + UP * 9 - d) })
		local cloth = S.part({ size = Vector3.new(8.6, 0.2, 0.15), color = cG, mat = "Fabric", life = L })
		local st = { h = 0, fall = 0 }
		S.loop(function(dt, t)
			if not cloth.Parent then
				return false
			end
			local hinge = CFrame.lookAt(B + UP * (9 - 8.6 * st.fall), B + UP * (9 - 8.6 * st.fall) - d)
			local h = math.max(0.2, st.h * 8.6)
			cloth.Size = Vector3.new(8.6, h, 0.15)
			-- cadendo il telo ruota in avanti attorno al bordo in basso
			local cf = CFrame.lookAt(B, B - d) * CFrame.Angles(-st.fall * math.pi / 2, 0, 0) * CFrame.new(0, h / 2 + 0.1, 0)
			if st.fall <= 0 then
				cf = hinge * CFrame.new(0, -h / 2, 0)
			end
			cloth.CFrame = cf
			return true
		end, L)
		S.anim(0.4, function(a)
			st.h = a
		end)
		S.say(bar, "SI GIRA! EFFETTI IN POST-PRODUZIONE...", cN, 1)
		S.show("meter", B + UP * 10.5, { tx = "EFFETTO", c = cN, dur = 1 })
		-- meteorite finto
		G.after(0.5, function()
			if not u.alive then
				return
			end
			S.warn(P, 3.5, 0.9, c)
			local rock = S.part({ shape = "Ball", size = Vector3.new(3, 3, 3), color = ROCK, mat = "Foil", life = 2 })
			local cr1 = S.part({ shape = "Ball", size = Vector3.new(1, 1, 1), color = CRATER, life = 2 })
			local from = P - side * 14 + UP * 22
			S.anim(0.9, function(a)
				local p = from:Lerp(P + UP * 1.5, a)
				if rock.Parent then
					rock.CFrame = CFrame.new(p) * CFrame.Angles(a * 8, a * 5, 0)
					cr1.CFrame = rock.CFrame * CFrame.new(1.1, 0.6, 0.4)
				end
			end, function()
				if not u.alive then
					return
				end
				S.show("label", P + UP * 6, { tx = "TONF!", c = ROCK, size = 1.2 })
				S.say(rock, "...E' DI POLISTIROLO!", ROCK, 0.8)
				S.hit(u, P, 3.5, 8 * k, { knock = 10, stun = 0.7, fx = item.fx, bag = bag })
				S.fly(rock, rock.Position, P + side * 6 + UP * 1.5, 0.6, 3)
				S.fly(cr1, cr1.Position, P + side * 6 + UP * 2, 0.6, 3)
				S.fade(rock, 0.7)
				S.fade(cr1, 0.7)
			end)
		end, "green meteorite")
		-- il telo cade in avanti
		G.after(1.7, function()
			if not u.alive then
				return
			end
			S.say(poleA, "SI STACCA!", cN, 0.6)
			S.warn(P, 4.5, 0.7, cG)
			S.show("glyphs", B + UP * 9, { tx = "!", c = cN, n = 3 })
		end, "green avviso")
		G.after(2.4, function()
			if not u.alive then
				return
			end
			S.anim(0.3, function(a)
				st.fall = S.ease.out(a)
			end, function()
				if not u.alive then
					return
				end
				S.show("label", P + UP * 5, { tx = "TELO GIU'!", c = cG, size = 1.2 })
				S.fx("poof", { c = cG, pos = P, r = 4.5 })
				S.hit(u, P, 4.5, 7 * k, { knock = 6, slow = 2, fx = item.fx, bag = bag })
				S.say(bar, "...DA RIFARE!", cN, 0.8)
			end)
		end, "green telo")
		G.after(3.3, function()
			for _, p in ipairs({ poleA, poleB, bar, cloth }) do
				if p.Parent then
					S.fade(p, 0.4)
				end
			end
		end, "green via")
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			G.after(0.25, function()
				shoot(ps, item)
			end, "green screen")
		end,
	}
end
