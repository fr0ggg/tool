-- RADIO (stella J, buff): la musica a palla che ti fa correre di piu' resta. In piu' sulla tua spalla la
-- radiolina allunga l'antenna, gracchia "FRSSSH..." e parte il NOTIZIARIO DEL TRAFFICO: "CODA IN ARRIVO
-- SUL NEMICO!". Attraverso di lui si accende una corsia a strisce (l'avviso) e di colpo ci sfrecciano
-- sopra due macchinine che suonano "BIP! BIP!" e per ultimo un camion: "PEEEP!", che lo spazza via.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local RED = Color3.fromRGB(210, 50, 45)
	local CREAM = Color3.fromRGB(245, 235, 205)
	local ASPH = Color3.fromRGB(60, 60, 65)
	local TIRE = Color3.fromRGB(25, 25, 25)
	local CARC = { Color3.fromRGB(70, 140, 240), Color3.fromRGB(250, 200, 40), Color3.fromRGB(240, 120, 40) }

	local function news(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local cR = item.colors[1] or RED
		local cC = item.colors[2] or CREAM
		local c = G.fxColor(item.fx, cR)
		local radio = S.prop("appliance", "radio", { cR, cC, ASPH }, 1.8)
		S.remove(radio, 3.4)
		local ant = S.part({ size = Vector3.new(0.12, 1, 0.12), color = Color3.fromRGB(200, 200, 210), mat = "Metal", life = 3.4 })
		local st = { len = 0.5 }
		S.loop(function(dt, t)
			if not (radio.Parent and u.alive and u.root) or t > 3.3 then
				return false
			end
			local cf = u.root.CFrame * CFrame.new(1.6, 2.6 + math.sin(t * 12) * 0.1, 0)
			S.place(radio, cf)
			st.len = math.min(4, st.len + dt * 6)
			ant.Size = Vector3.new(0.12, st.len, 0.12)
			ant.CFrame = cf * CFrame.new(0.5, 1 + st.len / 2, 0) * CFrame.Angles(0, 0, -0.3)
			return true
		end, 3.4)
		S.say(radio, "FRSSSH...", cC, 0.5)
		S.show("glitch", u, { c = cC, dur = 0.4 })
		local P, side
		local L = 16
		local function car(i, col, big)
			if not (u.alive and P) then
				return
			end
			local w = big and 3 or 2.2
			local len = big and 6 or 3.6
			local body = S.part({ size = Vector3.new(w, big and 2.6 or 1.2, len), color = col, life = 1 })
			local cab = S.part({ size = Vector3.new(w * 0.85, 1, len * (big and 0.3 or 0.5)), color = big and cC or col, life = 1 })
			local w1 = S.part({ shape = "Cylinder", size = Vector3.new(w + 0.3, 1, 1), color = TIRE, life = 1 })
			local w2 = S.part({ shape = "Cylinder", size = Vector3.new(w + 0.3, 1, 1), color = TIRE, life = 1 })
			local A = P - side * L + UP * 0.6
			local B = P + side * L + UP * 0.6
			local seen, last = {}, A + UP
			S.say(body, big and "PEEEP!" or "BIP! BIP!", col, 0.6)
			S.anim(0.6, function(a)
				local p = A:Lerp(B, a)
				local cf = S.face(p, side)
				local hb = big and 1.3 or 0.6
				body.CFrame = cf * CFrame.new(0, hb + 0.3, 0)
				cab.CFrame = cf * CFrame.new(0, hb * 2 + 0.8, big and -len * 0.35 or 0.2)
				w1.CFrame = cf * CFrame.new(0, 0.5, -len * 0.32) * CFrame.Angles(0, 0, math.pi / 2)
				w2.CFrame = cf * CFrame.new(0, 0.5, len * 0.32) * CFrame.Angles(0, 0, math.pi / 2)
				S.sweep(u, last, p + UP, w * 0.5 + 0.6, (big and 6 or 3) * k, { knock = big and 34 or 14, up = big and 14 or 4, fx = item.fx, bag = bag }, seen)
				last = p + UP
			end, function()
				S.remove(body)
				S.remove(cab)
				S.remove(w1)
				S.remove(w2)
			end)
		end
		S.seq({
			{ 0.3, function()
				if not u.alive then
					return
				end
				local e = S.enemy(u, 50)
				local A = S.ground(G.pos(u))
				P = S.ground(e and G.pos(e) or (A + S.dir(u, ps.aim) * 14))
				local d = G.flatDir(A, P)
				if d.Magnitude < 0.5 then
					d = S.dir(u, ps.aim)
				end
				side = Vector3.new(-d.Z, 0, d.X)
				S.part({ size = Vector3.new(5, 0.1, L * 2), color = ASPH, transp = 0.2, life = 2.6, cf = S.face(P + UP * 0.08, side) })
				for j = -3, 3 do
					S.part({ size = Vector3.new(0.4, 0.12, 2), color = cC, neon = true, life = 2.6, cf = S.face(P + side * (j * 4.5) + UP * 0.12, side) })
				end
				S.warn(P, 3, 0.8, c)
				S.say(radio, "NOTIZIARIO DEL TRAFFICO!", cC, 0.9)
				S.show("label", P + UP * 6, { tx = "CODA IN ARRIVO!", c = c, size = 1 })
			end },
			{ 1.1, function()
				car(1, CARC[1], false)
			end },
			{ 1.45, function()
				car(2, CARC[2], false)
			end },
			{ 1.6, function()
				if P then
					S.warn(P, 3.5, 0.6, c)
				end
			end },
			{ 2.2, function()
				car(3, item.colors[3] or CARC[3], true)
			end },
			{ 2.9, function()
				if P and u.alive then
					S.say(radio, "TRAFFICO SCORREVOLE!", cC, 0.7)
					S.show("glyphs", radio, { tx = "♪", c = cC, n = 5, mode = "burst", dur = 0.6 })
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
			news(ps, item)
		end,
	}
end
