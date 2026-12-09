-- BRUCO MELA (stella O, mount): il bruchetto delle giostre dei piccoli ti porta in giro come sempre. Ogni
-- tanto pero' si ferma, "VAGONCINI, SI PARTE!", e i suoi vagoncini verdi si staccano e fanno un giro di giostra
-- tutto attorno al nemico (il cerchio e' l'avviso): "UIII!". Poi dal cielo cade la grande MELA ROSSA della
-- giostra, "MELA!", dritta su di lui, e dal buco in cima spunta la testa del bruco: "CUCU'! GNAM!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local LEAF = Color3.fromRGB(70, 190, 70)
	local STEM = Color3.fromRGB(110, 70, 35)
	local WHITE = Color3.fromRGB(250, 250, 250)

	local function ride(me, t, rec)
		local u = S.owner(rec)
		local model = me.model
		if not (S.alive(rec) and u and u.alive and model and model.Parent and t and t.alive) then
			return false
		end
		local item = rec.item
		local k = S.mul(item)
		local cG = item.colors[1] or LEAF
		local cR = item.colors[2] or Color3.fromRGB(225, 40, 40)
		local c = G.fxColor(item.fx, cR)
		S.hold(me, 2.9)
		local A = S.ground(me.pos)
		local P = S.ground(G.pos(t))
		local L = 3.1
		local segs = {}
		for i = 0, 3 do
			local sz = (i == 0) and 2.2 or 1.8
			segs[i] = S.part({ shape = "Ball", size = Vector3.new(sz, sz, sz), color = (i == 0) and cG:Lerp(WHITE, 0.25) or cG, life = L })
		end
		local eyeL = S.part({ shape = "Ball", size = Vector3.new(0.5, 0.5, 0.5), color = WHITE, life = L })
		local eyeR = S.part({ shape = "Ball", size = Vector3.new(0.5, 0.5, 0.5), color = WHITE, life = L })
		local apple = S.part({ shape = "Ball", size = Vector3.new(5.5, 5.5, 5.5), color = cR, transp = 1, life = L })
		local stem = S.part({ size = Vector3.new(0.4, 1.4, 0.4), color = STEM, transp = 1, life = L })
		local leaf = S.part({ shape = "Ball", size = Vector3.new(1.6, 0.3, 0.9), color = LEAF, transp = 1, life = L })
		local st = { mix = 0, ang = 0, spd = 5.5, apple = P + UP * 16, peek = -1 }
		S.loop(function(dt)
			if not (segs[0].Parent and S.alive(rec)) then
				return false
			end
			st.ang = st.ang + dt * st.spd
			for i = 0, 3 do
				local a = st.ang - i * 0.6
				local ring = P + Vector3.new(math.cos(a), 0, math.sin(a)) * 5 + UP * 1.1
				local pos = A:Lerp(ring, st.mix) + UP * (1 - st.mix) * 0.8
				if i == 0 and st.peek >= 0 then
					pos = st.apple + UP * (1.6 + 1.6 * st.peek)
				end
				segs[i].CFrame = CFrame.new(pos + UP * math.abs(math.sin(st.ang * 3 + i)) * 0.3)
			end
			local hp = segs[0].Position
			local tg = Vector3.new(-math.sin(st.ang), 0, math.cos(st.ang))
			if st.peek >= 0 then
				tg = G.flatDir(st.apple, G.pos(u))
				if tg.Magnitude < 0.1 then
					tg = Vector3.new(0, 0, 1)
				end
			end
			local sd = Vector3.new(-tg.Z, 0, tg.X)
			eyeL.CFrame = CFrame.new(hp + tg * 0.9 + sd * 0.4 + UP * 0.4)
			eyeR.CFrame = CFrame.new(hp + tg * 0.9 - sd * 0.4 + UP * 0.4)
			apple.CFrame = CFrame.new(st.apple)
			stem.CFrame = CFrame.new(st.apple + UP * 3) * CFrame.Angles(0, 0, 0.3)
			leaf.CFrame = CFrame.new(st.apple + UP * 3.1 + Vector3.new(0.8, 0, 0)) * CFrame.Angles(0, 0, -0.4)
			return true
		end, L)
		S.say(model, "VAGONCINI, SI PARTE!", cG, 0.7)
		S.warn(P, 5.5, 1.1, c)
		S.anim(0.5, function(a)
			st.mix = S.ease.out(a)
		end)
		S.seq({
			{ 0.5, function()
				S.say(segs[0], "UIII!", cG, 0.6)
			end },
			{ 1.1, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				S.show("label", P + UP * 6, { tx = "GIRA GIRA!", c = cG, size = 0.9 })
				S.show("ring", P + UP, { c = cG, r = 5.5, dur = 0.4 })
				S.hit(me, P, 5.5, 5 * k, { knock = 4, slow = 1.2, fx = item.fx, bag = rec })
				apple.Transparency = 0
				stem.Transparency = 0
				leaf.Transparency = 0
				S.warn(P, 3.6, 0.8, c)
			end },
			{ 1.7, function()
				local from = st.apple
				S.anim(0.2, function(a)
					st.apple = from:Lerp(P + UP * 2.75, a * a)
				end)
			end },
			{ 1.9, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				S.show("label", P + UP * 8, { tx = "MELA!", c = cR, size = 1.4 })
				S.fx("thud", { pos = P, r = 3.6 })
				S.shake(P, 0.5)
				S.hit(me, P, 3.6, 8 * k, { knock = 6, stun = 0.8, fx = item.fx, bag = rec })
				st.spd = 2
			end },
			{ 2.2, function()
				st.peek = 0
				S.anim(0.3, function(a)
					st.peek = S.ease.back(a)
				end)
				S.say(segs[0], "CUCU'! GNAM!", cG, 0.6)
				S.show("confetti", P + UP * 6, { c = cR, c2 = cG, n = 12 })
			end },
			{ 2.7, function()
				for i = 0, 3 do
					S.fade(segs[i], 0.3)
				end
				S.fade(eyeL, 0.3)
				S.fade(eyeR, 0.3)
				S.fade(apple, 0.3)
				S.fade(stem, 0.3)
				S.fade(leaf, 0.3)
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
				every = 6,
				range = 30,
				pause = 2.9,
				next = G.now() + 0.3,
				fn = function(me, t)
					return ride(me, t, rec)
				end,
			}
		end,
	}
end
