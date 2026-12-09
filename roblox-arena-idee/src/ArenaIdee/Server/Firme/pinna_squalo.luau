-- PINNA DI SQUALO (stella P, move): sfrecci rasoterra come una pinna che taglia l'acqua, come sempre. Ma e'
-- solo una PINNA FINTA di plastica con l'elastico! Si stacca dalla tua schiena, sguscia nel prato e gira
-- attorno al nemico lasciando un anello di schiuma (l'avviso): sopra di lui spunta "?!". Poi la pinna si
-- alza e sotto c'e'... un MATERASSINO gonfiabile a righe, ritto in piedi: "E' FINTA! SCHERZETTO!". Il
-- materassino gli cade addosso come una porta, "SPLAF!", e fa un ultimo rimbalzo: "BOING!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local GREY = Color3.fromRGB(120, 130, 145)
	local WHITE = Color3.fromRGB(240, 245, 250)
	local STRIPE_A = Color3.fromRGB(255, 120, 90)
	local STRIPE_B = Color3.fromRGB(255, 230, 120)

	local function prank(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local e = S.enemy(u, 55)
		if not e then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local cG = item.colors[1] or GREY
		local c = G.fxColor(item.fx, WHITE)
		local L = 3.2
		local P = S.ground(G.pos(e))
		local d = G.flatDir(G.pos(u), P)
		local side = Vector3.new(-d.Z, 0, d.X)
		local fin = S.part({ shape = "Wedge", size = Vector3.new(0.35, 2.2, 2.4), color = cG, life = L })
		local strap = S.part({ size = Vector3.new(0.4, 0.25, 1.6), color = WHITE, life = L })
		local mats = {}
		for i = 1, 4 do
			mats[i] = S.part({ size = Vector3.new(2.2, 0.7, 2.05), color = (i % 2 == 0) and STRIPE_B or STRIPE_A, transp = 1, life = L })
		end
		local hinge = P + side * 4.2
		local st = { fp = G.pos(u) + UP * 1, fd = d, rise = 0, fall = 0, mat = false, bounce = 0 }
		S.loop(function(dt, t)
			if not fin.Parent then
				return false
			end
			local fc = CFrame.lookAt(st.fp, st.fp + st.fd) * CFrame.new(0, st.rise, 0)
			fin.CFrame = fc * CFrame.Angles(0, math.pi, 0)
			strap.CFrame = fc * CFrame.new(0, -1, 0)
			if st.mat then
				-- il materassino ruota attorno al bordo a terra, da ritto a disteso sul nemico
				local a = st.fall * (math.pi / 2) - st.bounce * 0.25
				local hc = CFrame.lookAt(hinge, hinge - side) * CFrame.Angles(-a, 0, 0)
				for i = 1, 4 do
					mats[i].CFrame = hc * CFrame.new(0, 0.35 + (i - 0.5) * 2.05, 0) * CFrame.Angles(math.pi / 2, 0, 0)
				end
			end
			return true
		end, L)
		local foam = 0
		local function trail(q)
			if foam < 8 then
				foam = foam + 1
				local b = S.part({ shape = "Ball", size = Vector3.new(0.8, 0.5, 0.8), color = WHITE, life = 1.8, pos = S.ground(q) + UP * 0.25 })
				S.fade(b, 1.6)
			end
		end
		S.seq({
			{ 0.2, function()
				local from = st.fp
				local to = P - d * 4 + UP * 0.6
				st.fd = G.flatDir(from, to)
				S.anim(0.5, function(a)
					st.fp = from:Lerp(to, a)
				end)
			end },
			{ 0.7, function()
				if not u.alive then
					return
				end
				S.warn(P, 4.2, 1.3, c)
				S.show("glyphs", P + UP * 5, { tx = "?!", c = cG, n = 3, mode = "rise" })
				local a0 = math.atan2(-d.Z, -d.X)
				local last = 0
				S.anim(0.8, function(a)
					local an = a0 + a * math.pi * 1.5
					local q = P + Vector3.new(math.cos(an), 0, math.sin(an)) * 4.2 + UP * 0.6
					st.fd = G.flatDir(st.fp, q)
					st.fp = q
					if a - last > 0.12 then
						last = a
						trail(q)
					end
				end)
			end },
			{ 1.5, function()
				st.fp = hinge + UP * 0.6
				st.fd = d
				st.mat = true
				for i = 1, 4 do
					mats[i].Transparency = 0
				end
				S.anim(0.25, function(a)
					st.rise = a * 9.2
				end)
				S.say(hinge + UP * 10, "E' FINTA! SCHERZETTO!", STRIPE_A, 0.9)
			end },
			{ 1.75, function()
				S.anim(0.25, function(a)
					st.fall = a * a
				end)
				S.fade(fin, 0.2)
				S.fade(strap, 0.2)
			end },
			{ 2.0, function()
				if not u.alive then
					return
				end
				S.show("label", P + UP * 4, { tx = "SPLAF!", c = STRIPE_A, size = 1.3 })
				S.shake(P, 0.4)
				S.hit(u, P, 4.2, 8 * k, { knock = 4, stun = 0.8, fx = item.fx, bag = bag })
				S.warn(P, 3.5, 0.5, c)
				S.anim(0.5, function(a)
					st.bounce = math.sin(a * math.pi)
				end)
			end },
			{ 2.5, function()
				if u.alive then
					S.show("label", P + UP * 5, { tx = "BOING!", c = STRIPE_B, size = 1 })
					S.hit(u, P, 3.5, 3 * k, { knock = 10, up = 10, fx = item.fx, bag = bag })
				end
				for i = 1, 4 do
					S.fade(mats[i], 0.5)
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
			G.after(0.1, function()
				prank(ps, item)
			end, "pinna_squalo")
		end,
	}
end
