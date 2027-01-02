-- PACCA SULLA SPALLA (stella O, buff): la pacca che cura te e gli amici e vi fa correre resta. In piu' dietro
-- di te spunta una MANONA da allenatore che prende la rincorsa: "FORZA, CAMPIONE!" (davanti si accende la
-- corsia). "PAT!": la pacca d'incoraggiamento e' cosi' forte che parti a razzo lungo la corsia e travolgi
-- chi c'e' in mezzo ("PERMESSO!"). In fondo la scia fa "VROOM!" e la manona ti fa il pollice in su: "BRAVO!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local SKY = Color3.fromRGB(110, 185, 245)
	local SKIN = Color3.fromRGB(240, 195, 160)

	local function pat(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local e = S.enemy(u, 40)
		local k = S.mul(item)
		local bag = { item = item }
		local cS = item.colors[1] or SKIN
		local cA = item.colors[2] or SKY
		local c = G.fxColor(item.fx, cA)
		local A = S.ground(G.pos(u))
		local d = e and G.flatDir(A, G.pos(e)) or S.dir(u, ps.aim)
		local LEN = 22
		local B = S.ground(A + d * LEN)
		local L = 3.2
		local palm = S.part({ size = Vector3.new(3, 3.2, 0.9), color = cS, life = L })
		local cuff = S.part({ shape = "Cylinder", size = Vector3.new(1.2, 3.4, 3.4), color = cA, mat = "Fabric", life = L })
		local thumb = S.part({ shape = "Cylinder", size = Vector3.new(1.8, 0.8, 0.8), color = cS, life = L })
		local fing = {}
		for i = 1, 4 do
			fing[i] = S.part({ shape = "Cylinder", size = Vector3.new(2, 0.7, 0.7), color = cS, life = L })
		end
		-- back = rincorsa (0..1), up = pollice in su, at = dove sta la mano
		local st = { back = 0, up = 0, follow = true, at = A }
		S.loop(function(dt, t)
			if not palm.Parent then
				return false
			end
			if st.follow then
				st.at = G.pos(u)
			end
			local p = st.at + UP * 2.5 - d * (2.2 + st.back * 3) + UP * st.back * 1.5
			local cf = CFrame.lookAt(p, p + d) * CFrame.Angles(st.back * 0.5 - st.up * 1.4, 0, 0)
			palm.CFrame = cf
			cuff.CFrame = cf * CFrame.new(0, -2.1, 0) * CFrame.Angles(0, 0, math.pi / 2)
			for i = 1, 4 do
				local curl = st.up
				fing[i].CFrame = cf * CFrame.new((i - 2.5) * 0.75, 2.4 - curl * 1.6, -curl * 0.8) * CFrame.Angles(0, 0, math.pi / 2) * CFrame.Angles(0, 0, 0)
			end
			thumb.CFrame = cf * CFrame.new(1.7 + st.up * -0.6, 0.3 + st.up * 1.6, 0) * CFrame.Angles(0, 0, 0.6 + st.up * 1)
			return u.alive
		end, L)
		S.say(u.model, "FORZA, CAMPIONE!", cA, 0.8)
		local mid = (A + B) / 2
		S.part({ size = Vector3.new(5, 0.1, LEN), color = c, neon = true, transp = 0.65, life = 1, cf = CFrame.lookAt(mid + UP * 0.08, mid + UP * 0.08 + d) })
		S.warn(B, 5, 1.2, c)
		S.anim(0.6, function(a)
			st.back = S.ease.out(a)
		end)
		G.after(0.75, function()
			if not u.alive then
				return
			end
			S.anim(0.1, function(a)
				st.back = 1 - a
			end)
			S.show("label", G.pos(u) + UP * 6, { tx = "PAT!", c = cS, size = 1.3 })
			S.show("smoke", G.pos(u), { c = cA, n = 6 })
			G.motion(u, "dash", d * 70, 0.35)
			-- la corsia si riempie dal fondo vicino al fondo lontano: chi c'e' dentro viene travolto
			local seen = {}
			local prev = A
			S.anim(0.4, function(a)
				local cur = A:Lerp(B, a)
				local hit = S.sweep(u, prev + UP * 1, cur + UP * 1, 2.6, 7 * k, { knock = 30, up = 6, fx = item.fx, bag = bag }, seen)
				for i = 1, #hit do
					S.show("label", G.pos(hit[i]) + UP * 4, { tx = "PERMESSO!", c = cA, size = 0.8 })
				end
				prev = cur
			end)
		end, "pacca pat")
		G.after(1.35, function()
			if not u.alive then
				return
			end
			st.follow = false
			st.at = B
			S.show("label", B + UP * 5, { tx = "VROOM!", c = c, size = 1.2 })
			S.show("ring", B + UP * 0.5, { c = cA, r = 5, n = 2, dur = 0.5 })
			S.hit(u, B, 5, 5 * k, { knock = 24, fx = item.fx, bag = bag })
			S.anim(0.3, function(a)
				st.up = S.ease.back(a)
			end)
			S.say(B + UP * 8, "BRAVO!", cS, 1)
			S.show("confetti", B + UP * 4, { c = cA, c2 = cS, n = 12 })
		end, "pacca bravo")
		G.after(2.6, function()
			S.fade(palm, 0.3)
			S.fade(cuff, 0.3)
			S.fade(thumb, 0.3)
			for i = 1, 4 do
				S.fade(fing[i], 0.3)
			end
		end, "pacca via")
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			G.after(0.15, function()
				pat(ps, item)
			end, "pacca_sulla_spalla")
		end,
	}
end
