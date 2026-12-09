-- RULLO (stella I, move): la passata di corsa resta. Poi accanto al nemico atterra un rullo da pittore
-- gigante e a terra si stende la striscia di vernice fresca (l'avviso): "PRIMA MANO!" e il rullo ci passa
-- sopra rotolando, stirando chi trova. Torna indietro, "SECONDA MANO!", e lo appiattisce come un foglio:
-- il nemico resta piccolo e colorato per un po'. Il pittore e' soddisfatto: "FRESCO DI VERNICE!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local PAINT = Color3.fromRGB(110, 190, 240)
	local L = 8

	local function roll(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local sz = math.clamp(item.size or 1, 0.8, 1.4)
		local cW = item.colors[1] or Color3.fromRGB(245, 245, 245)
		local cP = G.fxColor(item.fx, item.colors[2] or PAINT)
		local e = S.enemy(u, 50)
		local P = e and S.ground(G.pos(e)) or S.front(u, 14, ps.aim)
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.5 then
			d = S.dir(u, ps.aim)
		end
		local W = 6 * sz
		local A, B = P - d * L, P + d * L
		local roller = S.part({ shape = "Cylinder", size = Vector3.new(W, 2.6, 2.6), color = cP, mat = "Fabric", life = 3.2 })
		local core = S.part({ shape = "Cylinder", size = Vector3.new(W + 0.6, 0.6, 0.6), color = Color3.fromRGB(90, 90, 95), mat = "Metal", life = 3.2 })
		local stick = S.part({ size = Vector3.new(0.45, 7, 0.45), color = cW, life = 3.2 })
		local strip = S.part({ size = Vector3.new(W, 0.08, 0.1), color = cP, transp = 0.6, life = 3.2 })
		local st = { pos = A + UP * 20, spin = 0, back = 1, len = 0 }
		S.loop(function(dt, t)
			if not roller.Parent then
				return false
			end
			local cf = CFrame.lookAt(st.pos, st.pos + d) * CFrame.Angles(st.spin, 0, 0)
			roller.CFrame = cf
			core.CFrame = cf
			stick.CFrame = CFrame.lookAt(st.pos, st.pos + d) * CFrame.new(0, 3.2, 1.6 * st.back) * CFrame.Angles(0.45 * st.back, 0, 0)
			if strip.Parent then
				local m = A + d * (st.len / 2) + UP * 0.05
				strip.Size = Vector3.new(W, 0.08, math.max(0.1, st.len))
				strip.CFrame = CFrame.lookAt(m, m + d)
			end
			return true
		end, 3.2)
		-- il rullo atterra e la striscia fresca si srotola: e' l'avviso
		S.anim(0.3, function(a)
			st.pos = A + UP * (1.3 + 18 * (1 - a) * (1 - a))
		end, function()
			S.fx("thud", { pos = A, r = 2 })
			S.say(stick, "PRIMA MANO!", cP, 0.8)
		end)
		S.anim(0.5, function(a)
			st.len = L * 2 * a
		end)
		S.warn(P, 3.5, 0.9, cP)
		local function pass(from, to, t0, dmg, opts, dirSign, done)
			G.after(t0, function()
				local seen = {}
				local last = st.pos
				st.back = dirSign
				S.anim(0.5, function(a, dt)
					st.pos = from:Lerp(to, a) + UP * 1.3
					st.spin = st.spin - dirSign * dt * 12
					if u.alive then
						S.sweep(u, last, st.pos, W / 2, dmg * k, opts, seen)
					end
					last = st.pos
				end, done)
			end, "rullo passata")
		end
		pass(A, B, 0.9, 6, { knock = 0, slow = 1.5, fx = item.fx, bag = bag }, 1, function()
			S.say(stick, "SECONDA MANO!", cP, 0.8)
			S.warn(P, 3.5, 0.6, cP)
			strip.Transparency = 0.15
		end)
		pass(B, A, 2, 7, { knock = 16, up = 6, fx = item.fx, bag = bag }, -1, function()
			S.show("label", P + UP * 6, { tx = "FRESCO DI VERNICE!", c = cP, size = 1 })
			S.show("glyphs", P + UP * 3, { tx = "~", c = cP, n = 6 })
			if e and e.alive and (G.pos(e) - P).Magnitude < 9 then
				S.status(e, "shrink", 2, 1, u)
				S.show("tint", e, { c = cP, dur = 2 })
			end
			for _, p in ipairs({ roller, core, stick, strip }) do
				S.fade(p, 0.5)
			end
		end)
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			G.after(0.2, function()
				roll(ps, item)
			end, "rullo")
		end,
	}
end
