-- FIFONE (stella O, move): "AAAH!" dalla paura sparisci e ricompari lontanissimo, come sempre. Ma eri cosi'
-- spaventato che ti battevano i denti... e una DENTIERA A CARICA e' rimasta indietro, accanto al nemico!
-- Batte i denti tremando, "CLAC CLAC CLAC!", poi saltella fino ai suoi piedi (il cerchio avvisa) e "GNAC!",
-- gli morde la caviglia. Ci riprova, "GNAC GNAC!"... poi si spaventa anche lei, "AAAH!", e scappa via.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local GUM = Color3.fromRGB(240, 120, 140)
	local TOOTH = Color3.fromRGB(250, 250, 240)
	local KEY = Color3.fromRGB(255, 210, 60)

	local function teeth(ps, item)
		local u = ps.unit
		local e = u and u.alive and S.enemy(u, 90)
		if not e then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local cK = item.colors[1] or KEY
		local c = G.fxColor(item.fx, GUM)
		local L = 3
		local P = S.ground(G.pos(e))
		local d = G.flatDir(P, G.pos(u))
		if d.Magnitude < 0.1 then
			d = Vector3.new(0, 0, 1)
		end
		local side = Vector3.new(-d.Z, 0, d.X)
		local gumT = S.part({ size = Vector3.new(2.6, 0.6, 2), color = GUM, life = L })
		local gumB = S.part({ size = Vector3.new(2.6, 0.6, 2), color = GUM, life = L })
		local toothT = S.part({ size = Vector3.new(2.3, 0.55, 0.5), color = TOOTH, life = L })
		local toothB = S.part({ size = Vector3.new(2.3, 0.55, 0.5), color = TOOTH, life = L })
		local stem = S.part({ shape = "Cylinder", size = Vector3.new(0.8, 0.25, 0.25), color = cK, mat = "Metal", life = L })
		local wing = S.part({ size = Vector3.new(0.15, 0.9, 1.4), color = cK, mat = "Metal", life = L })
		local st = { pos = P + side * 5, face = -side, open = 0.2, hop = 0, chat = 1 }
		S.loop(function(dt, t)
			if not gumT.Parent then
				return false
			end
			local jaw = st.open + st.chat * 0.25 * math.abs(math.sin(t * 28))
			local base = st.pos + UP * (0.5 + st.hop + st.chat * 0.08 * math.sin(t * 50))
			local cf = CFrame.lookAt(base, base + st.face)
			local top = cf * CFrame.new(0, 0.3, 0.9) * CFrame.Angles(jaw, 0, 0) * CFrame.new(0, 0, -0.9)
			gumB.CFrame = cf
			toothB.CFrame = cf * CFrame.new(0, 0.5, -0.8)
			gumT.CFrame = top * CFrame.new(0, 0.65, 0)
			toothT.CFrame = top * CFrame.new(0, 0.15, -0.8)
			stem.CFrame = cf * CFrame.new(0, 0.3, 1.4) * CFrame.Angles(0, math.pi / 2, 0)
			wing.CFrame = cf * CFrame.new(0, 0.3, 1.9) * CFrame.Angles(0, 0, t * 9)
			return true
		end, L)
		S.fx("poof", { c = TOOTH, pos = st.pos + UP, r = 2 })
		S.say(st.pos + UP * 3, "CLAC CLAC CLAC!", c, 0.6)
		S.show("glyphs", st.pos + UP * 2, { tx = "!", c = TOOTH, n = 4, mode = "burst" })
		-- due morsi: saltella, cerchio, GNAC
		local words = { "GNAC!", "GNAC GNAC!" }
		for n = 1, 2 do
			local T
			G.after(0.3 + (n - 1) * 0.85, function()
				if not (u.alive and gumT.Parent) then
					return
				end
				T = S.ground(e.alive and G.pos(e) or P)
				S.warn(T, 3, 0.6, c)
				local from = st.pos
				local to = T + G.flatDir(T, from) * 1.2
				st.face = G.flatDir(from, T)
				S.anim(0.55, function(a)
					st.pos = from:Lerp(to, a)
					st.hop = math.abs(math.sin(a * math.pi * 3)) * 1.2
					st.open = 0.2 + 0.5 * a
				end)
			end, "fifone salto")
			G.after(0.9 + (n - 1) * 0.85, function()
				if not (u.alive and gumT.Parent and T) then
					return
				end
				st.hop = 0
				S.anim(0.1, function(a)
					st.open = 0.7 * (1 - a)
				end)
				S.show("label", T + UP * 5, { tx = words[n], c = c, size = 1 })
				S.fx("bite", { pos = T + UP })
				S.hit(u, T, 3, (n == 1 and 6 or 5) * k, { knock = 12, stun = (n == 1) and 0.5 or nil, slow = (n == 2) and 1.2 or nil, fx = item.fx, bag = bag })
			end, "fifone morso")
		end
		-- si spaventa anche lei e scappa
		G.after(2.0, function()
			if not gumT.Parent then
				return
			end
			st.chat = 1.6
			S.say(gumT, "AAAH!", TOOTH, 0.5)
			local from = st.pos
			local away = from + d * 10
			st.face = d
			S.anim(0.6, function(a)
				st.pos = from:Lerp(away, a)
				st.hop = math.abs(math.sin(a * math.pi * 5)) * 1.5
			end)
			for _, p in ipairs({ gumT, gumB, toothT, toothB, stem, wing }) do
				S.fade(p, 0.7)
			end
		end, "fifone scappa")
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			G.after(0.2, function()
				teeth(ps, item)
			end, "fifone")
		end,
	}
end
