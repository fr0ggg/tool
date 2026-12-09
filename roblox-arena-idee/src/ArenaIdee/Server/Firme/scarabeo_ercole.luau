-- SCARABEO ERCOLE (stella N, mount): cavalchi lo scarabeo grosso come un'auto che scaraventa via tutti come
-- sempre. Ogni tanto pero' fa SOLLEVAMENTO PESI: "PESO MASSIMO!", gli si illumina il corno dorato, corre
-- sotto il nemico (cerchio = avviso) e lo infila sul corno come un bilanciere. Fa tre piegamenti contando
-- "UNO! DUE! TRE!", spuntano tre cartellini dei giudici "10! 10! 10!"... e con "RECORD!" lo lancia lontano
-- tra i coriandoli.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local GOLD = Color3.fromRGB(255, 200, 60)
	local WHITE = Color3.fromRGB(250, 250, 250)

	local function lift(me, t, rec)
		local model = me.model
		if not (model and model.Parent and t and t.alive and S.alive(rec)) then
			return false
		end
		local item = rec.item
		local k = S.mul(item)
		local cO = item.colors[1] or Color3.fromRGB(110, 110, 50)
		local c = G.fxColor(item.fx, GOLD)
		S.hold(me, 3.3)
		local A = me.pos
		local P = S.ground(G.pos(t))
		local d = G.flatDir(A, P)
		if d.Magnitude < 0.1 then
			d = me.facing or Vector3.new(0, 0, -1)
		end
		me.facing = d
		local h = S.height(model)
		local L = 3.3
		local horn = S.part({ size = Vector3.new(0.9, 0.9, h * 0.9), color = GOLD, mat = "Metal", life = L })
		local tip = S.part({ shape = "Ball", size = Vector3.new(1.4, 1.4, 1.4), color = GOLD, neon = true, life = L })
		-- tilt = corno in su, bob = piegamenti
		local st = { tilt = 0.2, bob = 0 }
		S.loop(function()
			if not (horn.Parent and model.Parent and me.alive) then
				return false
			end
			local base = S.face(me.pos + UP * (h * 0.15 - st.bob), d) * CFrame.new(0, 0, -h * 0.45) * CFrame.Angles(st.tilt, 0, 0)
			horn.CFrame = base * CFrame.new(0, 0, -h * 0.45)
			tip.CFrame = base * CFrame.new(0, 0, -h * 0.9)
			return S.alive(rec)
		end, L)
		S.say(model, "PESO MASSIMO!", GOLD, 0.8)
		S.show("sparkle", tip, { c = GOLD, n = 8 })
		S.warn(P, 3.8, 0.9, c)
		-- corre sotto il nemico: si ferma con la punta del corno sopra di lui
		local stop = P - d * (h * 1.2)
		if (stop - A):Dot(d) < 0 then
			stop = A
		end
		S.anim(0.6, function(a)
			if me.alive then
				me.pos = A:Lerp(Vector3.new(stop.X, A.Y, stop.Z), S.ease.inOut(a))
			end
		end)
		S.seq({
			{ 0.9, function()
				if not (me.alive and S.alive(rec)) then
					return
				end
				S.show("label", P + UP * 6, { tx = "HOP!", c = GOLD, size = 1.1 })
				local n = S.hit(me, P, 3.8, 5 * k, { knock = 0, stun = 1.9, fx = item.fx, bag = rec })
				if n > 0 then
					S.status(t, "lift", 1.8, 1, me)
				end
				S.anim(0.25, function(a)
					st.tilt = 0.2 + 0.6 * a
				end)
				S.warn(P, 3.8, 1.2, c)
			end },
		})
		local count = { "UNO!", "DUE!", "TRE!" }
		for i = 1, 3 do
			S.seq({ { 1.0 + i * 0.35, function()
				if not (me.alive and S.alive(rec)) then
					return
				end
				S.anim(0.3, function(a)
					st.bob = math.sin(a * math.pi) * h * 0.2
				end)
				S.show("label", P + UP * (6 + i), { tx = count[i], c = WHITE, size = 0.9 + i * 0.1 })
				S.hit(me, P, 3.8, 2 * k, { knock = 0, fx = item.fx, bag = rec })
			end } })
		end
		S.seq({
			{ 2.3, function()
				local side = Vector3.new(-d.Z, 0, d.X)
				for i = 1, 3 do
					S.show("label", A + side * (i - 2) * 4 + UP * (h + 4), { tx = "10!", c = (i == 2) and GOLD or WHITE, size = 1 })
				end
				S.warn(P, 4.5, 0.6, c)
			end },
			{ 2.9, function()
				if not (me.alive and S.alive(rec)) then
					return
				end
				S.anim(0.2, function(a)
					st.tilt = 0.8 + 0.6 * S.ease.back(a)
				end)
				S.show("label", P + UP * 10, { tx = "RECORD!", c = GOLD, size = 1.5 })
				S.show("confetti", P + UP * 5, { c = GOLD, c2 = cO, n = 16 })
				S.hit(me, P, 4.5, 9 * k, { knock = 30, up = 26, fx = item.fx, bag = rec })
			end },
		})
		return true
	end

	return {
		onUnit = function(u, rec)
			if not u.model then
				return
			end
			u.special = {
				every = 7,
				range = 30,
				pause = 3.3,
				next = G.now() + 0.4,
				fn = function(me, t)
					return lift(me, t, rec)
				end,
			}
		end,
	}
end
