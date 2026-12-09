-- LAMIERA (stella T, shield): il lastrone di lamiera davanti a te para i colpi come sempre. In piu'
-- accanto al nemico spunta una seconda LAMIERA, alta e sottile, appesa a una corda: e' il TUONO FINTO
-- del teatro! Un guantone la scuote e lei ondeggia tutta, "BRRRUUUMMM...", e il nemico trema (gli
-- anelli per terra sono l'avviso). Poi il guantone la tira indietro, "UN ULTIMO...", e la molla di
-- colpo: "SBADABANG!", l'onda di rumore lo spinge via stordito. La lamiera vibra ancora: "...ECO".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local STEEL = Color3.fromRGB(175, 185, 195)
	local RUST = Color3.fromRGB(170, 95, 55)
	local GLOVE = Color3.fromRGB(240, 200, 60)
	local N = 6

	local function go(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local e = S.enemy(u, 40)
		if not e then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local c1 = item.colors[1] or STEEL
		local c2 = item.colors[2] or RUST
		local c = G.fxColor(item.fx, Color3.fromRGB(150, 200, 255))
		local P = S.ground(G.pos(e))
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.1 then
			d = S.dir(u, ps.aim)
		end
		local side = Vector3.new(-d.Z, 0, d.X)
		local Q = P + side * 4.5
		local L = 3.7
		local strips = {}
		for i = 1, N do
			local col = (i % 2 == 0) and c1 or c1:Lerp(c2, 0.35)
			strips[i] = S.part({ size = Vector3.new(6, 1.45, 0.2), color = col, mat = "CorrodedMetal", life = L })
		end
		local rope = S.part({ size = Vector3.new(0.15, 6, 0.15), color = Color3.fromRGB(120, 90, 60), mat = "Fabric", life = L })
		local glove = S.part({ shape = "Ball", size = Vector3.new(1.6, 1.6, 1.6), color = GLOVE, life = L })
		-- rise = quanto e' uscita, amp = ondeggio, lean = tirata indietro (verso +side)
		local st = { rise = 0, amp = 0, lean = 0 }
		S.loop(function(dt, t)
			if not strips[1].Parent then
				return false
			end
			local low = UP * (-10 * (1 - st.rise))
			for i = 1, N do
				local y = 1.2 + (i - 0.5) * 1.45
				local w = math.sin(t * 22 + i * 0.9) * st.amp
				local off = side * (w + st.lean * (1 - i / N))
				local pos = Q + low + UP * y + off
				strips[i].CFrame = CFrame.lookAt(pos, pos - side) * CFrame.Angles(w * 0.25, 0, 0)
			end
			local top = Q + low + UP * 9.9
			rope.CFrame = CFrame.new(top + UP * 3)
			glove.CFrame = CFrame.new(Q + low + UP * 1 + side * (0.6 + st.lean + math.sin(t * 22) * st.amp))
			return u.alive
		end, L)
		S.anim(0.35, function(a)
			st.rise = S.ease.back(a)
		end)
		S.say(Q + UP * 11, "SI PROVA IL TUONO!", c1, 0.7)
		S.seq({
			{ 0.4, function()
				S.anim(0.3, function(a)
					st.amp = 0.7 * a
				end)
				S.show("label", Q + UP * 8, { tx = "BRRRUUUMMM...", c = c1, size = 1.1 })
				S.show("ring", P + UP * 0.5, { c = c, r = 5 })
				S.warn(P, 4, 0.8, c)
				S.shake(P, 0.5)
			end },
			{ 1.2, function()
				if not u.alive then
					return
				end
				S.show("glyphs", P + UP * 3, { tx = "~", c = c, n = 6, mode = "spin" })
				S.hit(u, P, 4, 4 * k, { knock = 3, slow = 1.2, fx = item.fx, bag = bag })
			end },
			{ 1.4, function()
				st.amp = 0
				S.say(glove, "UN ULTIMO...", GLOVE, 0.6)
				S.anim(0.5, function(a)
					st.lean = 1.8 * S.ease.out(a)
				end)
				S.warn(P, 4.5, 0.7, c)
			end },
			{ 2.1, function()
				if not u.alive then
					return
				end
				st.lean = -0.6
				st.amp = 1.4
				S.anim(0.6, function(a)
					st.amp = 1.4 * (1 - a)
					st.lean = -0.6 * (1 - a)
				end)
				S.show("label", P + UP * 6, { tx = "SBADABANG!", c = c2, size = 1.4 })
				S.show("ring", Q + UP * 3, { c = c1, r = 9 })
				S.shake(P, 1.2)
				S.cone(u, Q, -side, 10, 70, 9 * k, { knock = 34, stun = 0.8, fx = item.fx, bag = bag })
			end },
			{ 2.8, function()
				S.say(Q + UP * 10, "...ECO", c1, 0.5)
			end },
			{ 3.25, function()
				for i = 1, N do
					S.fade(strips[i], 0.3)
				end
				S.fade(rope, 0.3)
				S.fade(glove, 0.3)
			end },
		})
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			G.after(0.2, function()
				go(ps, item)
			end, "lamiera")
		end,
	}
end
