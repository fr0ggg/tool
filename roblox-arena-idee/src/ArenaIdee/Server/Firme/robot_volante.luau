-- ROBOT VOLANTE (stella S, move): il robottino a elica che ti prende per le spalle e ti porta in volo resta.
-- In piu' un suo collega gentilissimo vola dal nemico: "PASSAGGIO GRATIS!". Gli si posa sulle spalle (il
-- cerchio avvisa), "CINTURE ALLACCIATE!", e lo tira su... ma l'elica rallenta, tossisce sbuffi di fumo: "BIP?
-- PESO ECCESSIVO!". Sotto si accende il cerchio dell'atterraggio e il robottino lo molla: "TONF!". Poi
-- scende anche lui a zig-zag e si inchina tutto mortificato: "CHIEDO SCUSA!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local STEEL = Color3.fromRGB(180, 185, 195)
	local ORANGE = Color3.fromRGB(255, 130, 40)
	local SMOKE = Color3.fromRGB(120, 120, 125)

	local function lift(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local e = S.enemy(u, 50)
		if not e then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local cS = item.colors[1] or STEEL
		local cO = item.colors[2] or ORANGE
		local c = G.fxColor(item.fx, cO)
		local P = S.ground(G.pos(e))
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.1 then
			d = S.dir(u, ps.aim)
		end
		local L = 3.6
		local body = S.part({ shape = "Ball", size = Vector3.new(1.8, 1.8, 1.8), color = cS, mat = "Metal", life = L })
		local eye = S.part({ size = Vector3.new(0.9, 0.25, 0.1), color = c, neon = true, life = L })
		local mast = S.part({ size = Vector3.new(0.2, 0.8, 0.2), color = cS, mat = "Metal", life = L })
		local prop = S.part({ size = Vector3.new(3.4, 0.12, 0.45), color = cO, life = L })
		local claws = {}
		for i = 1, 2 do
			claws[i] = S.part({ size = Vector3.new(0.3, 1.4, 0.3), color = cO, mat = "Metal", life = L })
		end
		local st = { pos = G.pos(u) + UP * 6, spin = 0, v = 30, open = 0.5, tilt = 0 }
		S.loop(function(dt, t)
			if not body.Parent then
				return false
			end
			st.spin = st.spin + dt * st.v
			local cf = CFrame.new(st.pos) * CFrame.Angles(st.tilt * math.sin(t * 9), 0, st.tilt * math.cos(t * 7))
			body.CFrame = cf
			eye.CFrame = cf * CFrame.new(0, 0.2, -0.9)
			mast.CFrame = cf * CFrame.new(0, 1.2, 0)
			prop.CFrame = cf * CFrame.new(0, 1.6, 0) * CFrame.Angles(0, st.spin, 0)
			for i = 1, 2 do
				local s = (i == 1) and -1 or 1
				claws[i].CFrame = cf * CFrame.new(s * 0.7, -1.2, 0) * CFrame.Angles(0, 0, s * st.open)
			end
			return true
		end, L)
		S.say(body, "PASSAGGIO GRATIS!", c, 0.7)
		local from = st.pos
		S.anim(0.55, function(a)
			st.pos = from:Lerp(P + UP * 9, S.ease.inOut(a)) + UP * (3 * math.sin(a * math.pi))
		end)
		S.warn(P, 3.2, 0.75, c)
		S.seq({
			{ 0.55, function()
				local p0 = st.pos
				S.anim(0.2, function(a)
					st.pos = p0:Lerp(P + UP * 6.2, a)
				end)
			end },
			{ 0.8, function()
				if not u.alive then
					return
				end
				st.open = 0
				S.show("label", P + UP * 8, { tx = "CINTURE ALLACCIATE!", c = c, size = 0.9 })
				S.hit(u, P, 3.2, 3 * k, { knock = 0, up = 24, fx = item.fx, bag = bag })
				local p0 = st.pos
				S.anim(0.5, function(a)
					st.pos = p0 + UP * 6 * S.ease.out(a)
				end)
			end },
			{ 1.35, function()
				st.v = 8
				st.tilt = 0.25
				S.say(body, "BIP?... PESO ECCESSIVO!", Color3.fromRGB(255, 80, 60), 0.8)
				S.show("smoke", st.pos + UP * 1.5, { c = SMOKE, n = 6 })
				S.warn(P, 4, 0.85, cO)
			end },
			{ 2.2, function()
				if not u.alive then
					return
				end
				st.open = 0.8
				S.show("label", P + UP * 5, { tx = "TONF!", c = cO, size = 1.3 })
				S.shake(P, 0.7)
				S.fx("thud", { pos = P, r = 3 })
				S.hit(u, P, 4, 8 * k, { knock = 6, stun = 0.7, fx = item.fx, bag = bag })
				local p0 = st.pos
				S.anim(0.7, function(a)
					st.pos = p0:Lerp(P + UP * 2 - d * 3, a) + Vector3.new(math.sin(a * 18) * 1.2, 0, 0)
				end)
			end },
			{ 2.95, function()
				st.tilt = 0
				S.say(body, "CHIEDO SCUSA!", c, 0.6)
				local cf0 = body.CFrame
				S.anim(0.3, function(a)
					st.pos = cf0.Position - UP * 0.4 * math.sin(a * math.pi)
				end)
			end },
			{ 3.3, function()
				for _, p in ipairs({ body, eye, mast, prop, claws[1], claws[2] }) do
					S.fade(p, 0.25)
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
			G.after(0.15, function()
				lift(ps, item)
			end, "robot_volante")
		end,
	}
end
