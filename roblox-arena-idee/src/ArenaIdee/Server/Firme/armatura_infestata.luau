-- ARMATURA INFESTATA (stella L, summon): l'armatura vuota che para tutto e picchia forte resta. Ogni tanto
-- si ferma e si batte i guanti di ferro sul petto vuoto come su un tamburo: "DONG!" e "DOONG!", e ogni
-- colpo rimbomba fino al nemico (il cerchio a terra e' l'avviso). Al terzo colpo l'ELMO salta via per la
-- vibrazione, "OPS! LA TESTA!", vola ad arco e cade dritto in testa al nemico: "TOC! ELMO NUOVO!".
-- L'elmo gira su se stesso come un cappello troppo largo e il nemico resta stordito.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local DARK = Color3.fromRGB(20, 20, 25)
	local SMOKE = Color3.fromRGB(235, 245, 255)

	local function beat(me, t)
		if me.alive and me.model then
			S.pose(me.model, "ArmL", CFrame.Angles(math.rad(-80), 0, math.rad(40)), t)
			S.pose(me.model, "ArmR", CFrame.Angles(math.rad(-80), 0, math.rad(-40)), t)
			G.after(t + 0.05, function()
				if me.alive and me.model then
					S.pose(me.model, "ArmL", CFrame.Angles(math.rad(-40), 0, math.rad(-10)), 0.12)
					S.pose(me.model, "ArmR", CFrame.Angles(math.rad(-40), 0, math.rad(10)), 0.12)
				end
			end, "armatura pugno")
		end
	end

	local function play(me, target, rec)
		local u = S.owner(rec)
		if not (S.alive(rec) and u and u.alive and me.alive and me.model) then
			return false
		end
		local item = rec.item
		local k = S.mul(item)
		local cI = item.colors[1] or Color3.fromRGB(160, 165, 175)
		local cN = item.colors[3] or Color3.fromRGB(90, 255, 120)
		local c = G.fxColor(item.fx, cN)
		local P = S.ground(G.pos(target))
		local hTop = me.pos + UP * (S.height(me.model) * 0.5 + 0.5)
		S.hold(me, 3.1)
		S.say(me.model, "QUI DENTRO NON C'E' NESSUNO!", cN, 0.9)
		local function dong(t0, word, dmg)
			G.after(t0 - 0.6, function()
				if S.alive(rec) then
					S.warn(P, 3.5, 0.6, c)
					beat(me, 0.45)
				end
			end, "armatura carica")
			G.after(t0, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				S.show("label", me.pos + UP * 5, { tx = word, c = cI, size = 1 })
				S.show("ring", P, { c = c, r = 4, n = 2 })
				S.fx("pulse", { c = c, pos = P, r = 3.5 })
				S.hit(u, P, 3.5, dmg * k, { knock = 6, fx = item.fx, bag = rec })
			end, "armatura dong")
		end
		dong(0.7, "DONG!", 3)
		dong(1.3, "DOONG!", 3)
		local helm = S.part({ shape = "Cylinder", size = Vector3.new(1.8, 1.7, 1.7), color = cI, mat = "Metal", life = 3.4, transp = 1 })
		local slit = S.part({ size = Vector3.new(0.25, 1.2, 0.2), color = DARK, life = 3.4, transp = 1 })
		local plume = S.part({ shape = "Ball", size = Vector3.new(0.6, 1.2, 1.6), color = cN, neon = true, life = 3.4, transp = 1 })
		local hp = { pos = hTop, spin = 0 }
		local function setHelm()
			local cf = CFrame.new(hp.pos) * CFrame.Angles(0, hp.spin, 0)
			helm.CFrame = cf * CFrame.Angles(0, 0, math.pi / 2)
			slit.CFrame = cf * CFrame.new(0, 0.1, -0.85)
			plume.CFrame = cf * CFrame.new(0, 1.2, 0)
		end
		setHelm()
		G.after(1.4, function()
			if not (S.alive(rec) and me.alive and me.model) then
				return
			end
			beat(me, 0.3)
			S.say(me.model, "OPS! LA TESTA!", cN, 0.9)
			if target and target.alive then
				P = S.ground(G.pos(target))
			end
			S.show("smoke", hTop, { c = SMOKE, n = 5 })
			helm.Transparency, slit.Transparency, plume.Transparency = 0, 0, 0
			S.warn(P, 3, 0.9, c)
			local from = hTop
			local to = P + UP * 3.8
			S.anim(0.9, function(a)
				hp.pos = from:Lerp(to, a) + UP * (9 * 4 * a * (1 - a))
				hp.spin = a * math.pi * 4
				setHelm()
			end, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				S.show("label", P + UP * 7, { tx = "TOC! ELMO NUOVO!", c = cI, size = 1.2 })
				S.show("glyphs", P + UP * 5, { tx = "***", c = Color3.fromRGB(255, 230, 90), n = 6, mode = "spin", dur = 1.2 })
				S.hit(u, P, 3, 7 * k, { knock = 4, stun = 1, fx = item.fx, bag = rec })
				S.anim(0.9, function(a)
					hp.spin = a * math.pi * 6
					hp.pos = to + UP * math.abs(math.sin(a * 12)) * 0.3
					setHelm()
				end, function()
					S.fade(helm, 0.3)
					S.fade(slit, 0.3)
					S.fade(plume, 0.3)
				end)
			end)
		end, "armatura elmo")
		G.after(3.1, function()
			if me.alive and me.model then
				S.pose(me.model, "ArmL", CFrame.new(), 0.3)
				S.pose(me.model, "ArmR", CFrame.new(), 0.3)
			end
		end, "armatura riposo")
		return true
	end

	return {
		onUnit = function(u, rec)
			u.special = {
				every = 8,
				range = 40,
				pause = 3.1,
				next = G.now() + 0.4,
				fn = function(me, t)
					return play(me, t, rec)
				end,
			}
		end,
	}
end
