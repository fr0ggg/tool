-- PROTEGGERE (stella T, summon): la guardia del corpo robusta che si prende i colpi per te resta. In piu' ogni
-- tanto fa il CONTROLLO DI SICUREZZA: inforca gli occhiali scuri, allunga verso il nemico la sua bacchetta
-- telescopica col lumino rosso e gliela passa attorno: "bip... bip... BIIIP!" (il cerchio e' l'avviso, e a
-- ogni bip lui rallenta un po'). "NON E' AUTORIZZATO!": la guardia lo accompagna fuori con una spintona che
-- lo fa volare lontano. Poi si sistema gli occhiali: "ZONA SICURA.".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local BLACK = Color3.fromRGB(20, 20, 25)
	local REDL = Color3.fromRGB(255, 50, 50)
	local GREENL = Color3.fromRGB(80, 230, 90)

	local function scan(me, t, rec)
		if not (me.model and me.root and t and t.alive and S.alive(rec)) then
			return false
		end
		local item = rec.item
		local k = S.mul(item)
		local cB = item.colors[1] or Color3.fromRGB(50, 90, 200)
		local c = G.fxColor(item.fx, REDL)
		local P = S.ground(G.pos(t))
		local L = 3.2
		S.hold(me, 2.9)
		local h = S.height(me.model)
		local specs = S.part({ size = Vector3.new(1.6, 0.4, 0.3), color = BLACK, mat = "Glass", life = L })
		local stick = S.part({ shape = "Cylinder", size = Vector3.new(1, 0.25, 0.25), color = BLACK, mat = "Metal", life = L })
		local lamp = S.part({ shape = "Ball", size = Vector3.new(0.8, 0.8, 0.8), color = GREENL, neon = true, life = L })
		-- st.a = angolo del lumino attorno al nemico, st.r = raggio del giro, st.ext = quanto e' allungata
		local st = { a = 0, ext = 0, spin = 0 }
		S.loop(function(dt, tt)
			if not (lamp.Parent and me.root and me.model.Parent) then
				return false
			end
			local cf = me.root.CFrame
			local look = cf.LookVector
			specs.CFrame = CFrame.lookAt(cf.Position + UP * (h * 0.35) + look * 0.9, cf.Position + UP * (h * 0.35) + look * 3)
			st.a = st.a + dt * st.spin
			local hand = cf.Position + UP * 0.5 + cf.RightVector * 1.2 + look * 0.8
			local tip = P + UP * (1.5 + math.sin(tt * 4) * 1) + Vector3.new(math.cos(st.a), 0, math.sin(st.a)) * 2.4
			tip = hand:Lerp(tip, st.ext)
			local m = (hand + tip) / 2
			local len = math.max((tip - hand).Magnitude, 0.3)
			stick.Size = Vector3.new(len, 0.25, 0.25)
			stick.CFrame = CFrame.lookAt(m, tip) * CFrame.Angles(0, math.pi / 2, 0)
			lamp.CFrame = CFrame.new(tip)
			return t.alive and S.alive(rec)
		end, L)
		S.pose(me.model, "ArmR", CFrame.Angles(math.rad(-80), 0, 0), 0.25)
		S.say(me.model, "CONTROLLO DI SICUREZZA!", cB, 0.9)
		S.anim(0.4, function(a)
			st.ext = S.ease.out(a)
		end)
		st.spin = 5
		S.warn(P, 3, 1.5, c)
		local function beep(tx, i)
			lamp.Color = REDL
			S.show("label", P + UP * (4 + i), { tx = tx, c = REDL, size = 0.6 + i * 0.2 })
			if me.alive then
				S.hit(me, P, 3, 2 * k, { knock = 0, slow = 0.8, fx = item.fx, bag = rec })
			end
			G.after(0.15, function()
				if lamp.Parent then
					lamp.Color = GREENL
				end
			end, "proteggere")
		end
		S.seq({
			{ 0.6, function()
				beep("bip...", 0)
			end },
			{ 1.0, function()
				beep("bip...", 1)
			end },
			{ 1.4, function()
				st.spin = 11
				beep("BIIIP!", 2)
				S.warn(P, 3.4, 0.7, c)
			end },
			{ 1.6, function()
				lamp.Color = REDL
				S.say(me.model, "NON E' AUTORIZZATO!", REDL, 0.9)
			end },
			{ 2.1, function()
				st.spin = 0
				S.anim(0.15, function(a)
					st.ext = 1 - a * 0.3
				end)
				if me.alive and t.alive then
					S.show("label", P + UP * 7, { tx = "FUORI!", c = cB, size = 1.3 })
					local list = S.targets(me.team, P, 3.4)
					for i = 1, #list do
						S.hitOne(me, list[i].u, 8 * k, { knock = 40, up = 16, fx = item.fx, bag = rec })
					end
				end
			end },
			{ 2.5, function()
				S.pose(me.model, "ArmR", CFrame.new(), 0.3)
				S.say(me.model, "ZONA SICURA.", cB, 0.8)
				S.anim(0.3, function(a)
					st.ext = 0.7 * (1 - a)
				end)
			end },
			{ 2.9, function()
				S.fade(specs, 0.25)
				S.fade(stick, 0.25)
				S.fade(lamp, 0.25)
			end },
		})
		return true
	end

	return {
		onUnit = function(u, rec)
			u.special = {
				every = 7,
				range = 24,
				pause = 2.8,
				fn = function(me, t)
					return scan(me, t, rec)
				end,
			}
		end,
	}
end
