-- IRRIGAZIONE A GOCCIA (stella S, aura): goccia dopo goccia curi chi resta nella zona, come sempre. In piu'
-- il tubo nero serpeggia fino al nemico e un picchetto gli piega il gocciolatore sopra la testa. Ma la
-- goccia che si affaccia ha PAURA DEL VUOTO: "NON GUARDO GIU'!". Si aggrappa, si allunga come una gomma,
-- il tubo la scuote, "DAI, SALTA!"... "NO NO NO!". Alla fine molla la presa urlando, "AAAH!", e quella
-- gocciolina minuscola fa uno SPLASH gigantesco che lo sbalza via (il cerchio e' l'avviso).
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local HOSE = Color3.fromRGB(30, 30, 35)
	local WATER = Color3.fromRGB(80, 170, 255)
	local STAKE = Color3.fromRGB(80, 160, 70)
	local NZ = 8

	local function drip(ps, item)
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
		local cH = item.colors[1] or HOSE
		local cW = item.colors[2] or WATER
		local c = G.fxColor(item.fx, cW)
		local O = S.ground(G.pos(u))
		local P = S.ground(G.pos(e))
		local d = G.flatDir(O, P)
		if d.Magnitude < 0.1 then
			d = Vector3.new(0, 0, -1)
		end
		local side = Vector3.new(-d.Z, 0, d.X)
		local B = P + side * 2.4
		local L = 3.2
		local hose = S.part({ size = Vector3.new(0.35, 0.35, 0.2), color = cH, mat = "Fabric", life = L })
		local stake = S.part({ size = Vector3.new(0.35, NZ, 0.35), color = STAKE, mat = "Wood", life = L })
		local arm = S.part({ size = Vector3.new(0.3, 0.3, 2.6), color = cH, mat = "Fabric", life = L })
		local drop = S.part({ shape = "Ball", size = Vector3.new(0.5, 0.6, 0.5), color = cW, transp = 1, life = L })
		local eyes = {
			S.part({ shape = "Ball", size = Vector3.new(0.14, 0.14, 0.14), color = Color3.new(1, 1, 1), transp = 1, life = L }),
			S.part({ shape = "Ball", size = Vector3.new(0.14, 0.14, 0.14), color = Color3.new(1, 1, 1), transp = 1, life = L }),
		}
		-- stretch: quanto si allunga la goccia aggrappata; fall: quanto e' scesa; jig: scossone del tubo
		local st = { len = 0, rise = 0, show = false, stretch = 0, fall = 0, jig = 0 }
		S.loop(function(dt, t)
			if not hose.Parent then
				return false
			end
			-- finche' la goccia non molla, il gocciolatore insegue il nemico
			if not st.locked and e.alive then
				P = P:Lerp(S.ground(G.pos(e)), math.min(1, dt * 5))
				B = P + side * 2.4
			end
			local A = O + d * 1.5 + UP * 0.15
			local Z = A:Lerp(B + UP * 0.15, st.len)
			hose.Size = Vector3.new(0.35, 0.35, math.max(0.2, (Z - A).Magnitude))
			hose.CFrame = CFrame.lookAt((A + Z) / 2, Z + d * 0.01)
			local sy = NZ * st.rise
			local jig = math.sin(t * 50) * st.jig
			stake.CFrame = CFrame.new(B + UP * (sy - NZ / 2)) * CFrame.Angles(jig * 0.05, 0, jig * 0.05)
			arm.CFrame = CFrame.lookAt(B + UP * sy - side * 1.2, P + UP * sy) * CFrame.new(jig * 0.15, 0, 0)
			if st.show then
				local top = P + UP * (sy - 0.25)
				local h = 0.6 + st.stretch
				local y = top.Y - h / 2 - st.fall
				local wob = math.sin(t * 9) * 0.06 * (1 - st.fall / NZ)
				drop.Transparency = 0.1
				drop.Size = Vector3.new(0.5, h, 0.5)
				drop.CFrame = CFrame.new(Vector3.new(P.X, y, P.Z)) * CFrame.Angles(0, 0, wob)
				local ey = y + math.min(h / 2 - 0.15, 0.2)
				eyes[1].Transparency = 0
				eyes[2].Transparency = 0
				eyes[1].CFrame = CFrame.new(Vector3.new(P.X, ey, P.Z) - d * 0.25 - side * 0.1)
				eyes[2].CFrame = CFrame.new(Vector3.new(P.X, ey, P.Z) - d * 0.25 + side * 0.1)
			end
			return u.alive
		end, L)
		S.anim(0.3, function(a)
			st.len = S.ease.out(a)
		end, function()
			S.anim(0.25, function(a)
				st.rise = S.ease.back(a)
			end, function()
				st.show = true
				S.say(drop, "NON GUARDO GIU'!", cW, 0.8)
			end)
		end)
		S.seq({
			{ 0.95, function()
				S.anim(0.4, function(a)
					st.stretch = 1.6 * S.ease.out(a)
				end)
			end },
			{ 1.2, function()
				S.say(arm, "DAI, SALTA!", cH, 0.6)
				st.jig = 1
				S.anim(0.4, function(a)
					st.stretch = 1.6 - 0.8 * math.sin(a * math.pi * 3) * (1 - a)
				end, function()
					st.jig = 0
				end)
			end },
			{ 1.55, function()
				S.say(drop, "NO NO NO!", cW, 0.5)
				st.locked = true
				if not u.alive then
					return
				end
				S.warn(P, 4.5, 0.85, c)
			end },
			{ 2.05, function()
				S.say(drop, "AAAAH!", cW, 0.5)
				st.stretch = 0
				local topY = NZ - 0.25
				S.anim(0.35, function(a)
					st.fall = (topY - 0.6) * a * a
				end)
			end },
			{ 2.4, function()
				st.show = false
				drop.Transparency = 1
				eyes[1].Transparency = 1
				eyes[2].Transparency = 1
				if not u.alive then
					return
				end
				S.show("label", P + UP * 2, { tx = "plic", c = cW, size = 0.4 })
				S.show("label", P + UP * 7, { tx = "SPLAAASH!", c = cW, size = 1.5 })
				S.fx("geyser", { c = cW, pos = P, r = 4.5 })
				S.show("props", P + UP * 2, { c = cW, c2 = Color3.fromRGB(220, 245, 255), n = 12, mode = "ball", size = 0.4 })
				S.hit(u, P, 4.5, 10 * k, { knock = 18, up = 18, slow = 1.5, fx = item.fx, bag = bag })
			end },
			{ 2.8, function()
				for _, p in ipairs({ hose, stake, arm }) do
					S.fade(p, 0.3)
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
			G.after(0.2, function()
				drip(ps, item)
			end, "irrigazione_goccia")
		end,
	}
end
