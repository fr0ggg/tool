-- OCCHIALI DA AVIATORE (stella Q, move): occhialoni giu' e plani nel vento, come sempre. In piu' gli
-- occhialoni giganti si staccano e volano da soli sbattendo la cinghia di cuoio come due ali, "VROOOM!".
-- Davanti al nemico spunta una grossa ELICA DI LEGNO da aereo d'epoca, e va avviata a mano: "CONTATTO!",
-- gli occhialoni le danno una spinta... "TOF..." (uno sbuffo grigio), "TOF-TOF!"... e intanto a terra si
-- accende la corsia del vento (l'avviso). Al terzo colpo parte davvero: "BRRRRRM!", e la ventata lo spazza via.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local LEATHER = Color3.fromRGB(140, 90, 50)
	local GOLD = Color3.fromRGB(230, 185, 70)
	local GLASS = Color3.fromRGB(170, 220, 255)
	local WOOD = Color3.fromRGB(160, 105, 55)
	local PUFF = Color3.fromRGB(170, 170, 175)

	local function start(ps, item)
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
		local cL = item.colors[1] or LEATHER
		local cG = item.colors[2] or GOLD
		local c = G.fxColor(item.fx, GLASS)
		local P = S.ground(G.pos(e))
		local A = S.ground(G.pos(u))
		local d = G.flatDir(A, P)
		if d.Magnitude < 0.1 then
			d = Vector3.new(0, 0, 1)
		end
		local side = Vector3.new(-d.Z, 0, d.X)
		local Pr = P - d * math.min(6, math.max(3, (P - A).Magnitude * 0.45))
		local L = 3.3
		local rims, lenses = {}, {}
		for i = 1, 2 do
			rims[i] = S.part({ shape = "Cylinder", size = Vector3.new(0.5, 2, 2), color = cG, mat = "Metal", life = L })
			lenses[i] = S.part({ shape = "Cylinder", size = Vector3.new(0.6, 1.6, 1.6), color = GLASS, mat = "Glass", transp = 0.2, life = L })
		end
		local wingL = S.part({ size = Vector3.new(2.6, 0.15, 0.7), color = cL, mat = "Fabric", life = L })
		local wingR = S.part({ size = Vector3.new(2.6, 0.15, 0.7), color = cL, mat = "Fabric", life = L })
		-- l'elica: palo, ogiva e due pale
		local post = S.part({ size = Vector3.new(0.6, 3, 0.6), color = cL, mat = "Wood", life = L })
		local nose = S.part({ shape = "Ball", size = Vector3.new(1.3, 1.3, 1.3), color = cG, mat = "Metal", life = L })
		local blades = {}
		for i = 1, 2 do
			blades[i] = S.part({ size = Vector3.new(0.7, 2.6, 0.25), color = WOOD, mat = "Wood", life = L })
		end
		-- pos/fwd/flap: occhialoni; rise: elica che esce da terra; rot/speed: rotazione delle pale
		local st = { pos = G.pos(u) + UP * 4, fwd = d, flap = 1, rise = -4, rot = 0.3, speed = 0 }
		S.loop(function(dt, t)
			if not wingL.Parent then
				return false
			end
			local cf = CFrame.lookAt(st.pos, st.pos + st.fwd)
			local flap = math.sin(t * 18) * 0.7 * st.flap
			for i = 1, 2 do
				local x = (i == 1) and -0.75 or 0.75
				rims[i].CFrame = cf * CFrame.new(x, 0, 0) * CFrame.Angles(0, math.pi / 2, 0)
				lenses[i].CFrame = cf * CFrame.new(x, 0, -0.05) * CFrame.Angles(0, math.pi / 2, 0)
			end
			wingL.CFrame = cf * CFrame.new(-1.7, 0, 0.2) * CFrame.Angles(0, 0, flap) * CFrame.new(-1.2, 0, 0)
			wingR.CFrame = cf * CFrame.new(1.7, 0, 0.2) * CFrame.Angles(0, 0, -flap) * CFrame.new(1.2, 0, 0)
			st.rot = st.rot + st.speed * dt
			local hub = S.face(Pr + UP * (3.2 + st.rise), d)
			post.CFrame = hub * CFrame.new(0, -1.6, 0.3)
			nose.CFrame = hub * CFrame.new(0, 0, -0.4)
			for i = 1, 2 do
				blades[i].CFrame = hub * CFrame.Angles(0, 0, st.rot + i * math.pi) * CFrame.new(0, 1.4, -0.6)
			end
			return u.alive
		end, L)
		S.say(st.pos + UP * 2, "VROOOM!", cG, 0.5)
		S.anim(0.35, function(a)
			st.rise = -4 * (1 - S.ease.back(a))
		end)
		local p0 = st.pos
		local perch = Pr + side * 2 + UP * 6
		S.anim(0.45, function(a)
			st.pos = p0:Lerp(perch, S.ease.inOut(a))
		end)
		-- una spinta alla pala: gli occhialoni scendono di lato e la pala fa un pezzetto di giro
		local function push(turn, text, puffs)
			local from = st.pos
			S.anim(0.25, function(a)
				st.pos = from:Lerp(Pr + side * 1.5 + UP * 2, math.sin(a * math.pi))
			end)
			local r0 = st.rot
			S.anim(0.3, function(a)
				st.rot = r0 + turn * S.ease.out(a)
			end)
			S.show("label", Pr + UP * 6, { tx = text, c = PUFF, size = 0.9 })
			for j = 1, puffs do
				G.after((j - 1) * 0.15, function()
					S.show("smoke", Pr + UP * 3.2 - d * 0.8, { c = PUFF, n = 3 })
				end, "occhiali sbuffo")
			end
		end
		S.seq({
			{ 0.45, function()
				S.say(rims[1], "CONTATTO!", cG, 0.6)
			end },
			{ 0.65, function()
				push(1.2, "TOF...", 1)
				-- la corsia del vento: dall'elica fin oltre il nemico
				local far = P + d * 4
				local mid = (Pr + far) / 2
				S.part({ size = Vector3.new(4, 0.1, (far - Pr).Magnitude), color = c, neon = true, transp = 0.65, cf = CFrame.lookAt(mid + UP * 0.08, far + UP * 0.08), life = 1.2 })
				S.warn(P, 3.5, 1, c)
			end },
			{ 1.15, function()
				push(1.6, "TOF-TOF!", 2)
			end },
			{ 1.65, function()
				if not u.alive then
					return
				end
				st.speed = 40
				st.pos = Pr + side * 3 + UP * 6
				S.show("label", Pr + UP * 7, { tx = "BRRRRRM!", c = cG, size = 1.4 })
				S.show("glyphs", P + UP * 2, { tx = "~", c = Color3.new(1, 1, 1), n = 6 })
				S.show("smoke", P, { c = Color3.new(1, 1, 1), n = 6 })
				S.shake(Pr, 0.6)
				S.hit(u, P - d * 2.5, 4.5, 9 * k, { knock = 34, up = 8, fx = item.fx, bag = bag })
			end },
			{ 2.3, function()
				S.anim(0.5, function(a)
					st.speed = 40 * (1 - a)
				end)
				S.show("sparkle", st.pos, { c = cG, n = 6 })
				S.say(rims[1], "PRONTI AL DECOLLO!", cL, 0.6)
				local q0 = st.pos
				S.anim(0.7, function(a)
					local home = u.alive and (G.pos(u) + UP * 3) or q0
					st.pos = q0:Lerp(home, S.ease.inOut(a)) + UP * 3 * math.sin(a * math.pi)
					local dv = Vector3.new(home.X - q0.X, 0, home.Z - q0.Z)
					if dv.Magnitude > 0.1 then
						st.fwd = dv.Unit
					end
				end, function()
					for i = 1, 2 do
						S.fade(rims[i], 0.3)
						S.fade(lenses[i], 0.3)
						S.fade(blades[i], 0.3)
					end
					S.fade(wingL, 0.3)
					S.fade(wingR, 0.3)
					S.fade(post, 0.3)
					S.fade(nose, 0.3)
				end)
			end },
		})
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			G.after(0.15, function()
				start(ps, item)
			end, "occhiali_da_aviatore")
		end,
	}
end
