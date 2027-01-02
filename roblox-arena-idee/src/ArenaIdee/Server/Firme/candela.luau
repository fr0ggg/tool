-- CANDELA (stella F, arma): i colpetti di fiamma normali restano. Al primo colpo e poi ogni sesto la
-- fiamma si alza alta e tu fai le ombre cinesi: per terra si allunga verso il nemico l'ombra nera di
-- un lupo fatto con le mani, con le orecchie e la bocca che si apre ("AUUU!", cerchio d'avviso).
-- L'ombra morde due volte ("GNAM! GNAM!") e brucia, poi la fiamma torna piccola e l'ombra si dissolve.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local DARK = Color3.fromRGB(15, 12, 20)
	local FLAME = Color3.fromRGB(255, 170, 50)

	local function puppet(ps, item, w)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local foe = G.nearestEnemy(u.team, S.aim(u, ps.aim, 40), 16) or S.enemy(u, 30)
		if not foe then
			return
		end
		local k = S.mul(item)
		local cF = G.fxColor(item.fx, item.colors[2] or FLAME)
		item.ready = math.max(item.ready or 0, G.now() + 1.6)
		local lock = S.ground(G.pos(foe))
		local start = S.ground(G.pos(u))
		local d = G.flatDir(start, lock)
		local L = (lock - start).Magnitude
		-- la fiamma grande sopra la mano
		local flame = S.part({ shape = "Ball", size = Vector3.new(1, 1.6, 1), color = cF, neon = true, transp = 0.2, life = 2.2 })
		S.loop(function(dt, t)
			if not (flame.Parent and u.alive and u.root) then
				return false
			end
			local s = 1 + 0.9 * math.min(1, t * 3) * (1 - math.max(0, t - 1.7) * 2)
			flame.Size = Vector3.new(s, s * 1.7 + math.sin(t * 20) * 0.15, s)
			flame.CFrame = CFrame.new(u.root.Position + u.root.CFrame.LookVector * 1.5 + UP * 2.6)
			return true
		end, 2.2)
		-- il lupo d'ombra: testa, orecchie, mascella sopra e sotto (piatti per terra)
		local head = S.part({ size = Vector3.new(3, 0.08, 3), color = DARK, transp = 0.25, life = 2.4 })
		local ear1 = S.part({ shape = "Wedge", size = Vector3.new(0.08, 1.6, 1.2), color = DARK, transp = 0.25, life = 2.4 })
		local ear2 = S.part({ shape = "Wedge", size = Vector3.new(0.08, 1.6, 1.2), color = DARK, transp = 0.25, life = 2.4 })
		local jawU = S.part({ size = Vector3.new(1.4, 0.08, 3), color = DARK, transp = 0.25, life = 2.4 })
		local jawD = S.part({ size = Vector3.new(1.4, 0.08, 3), color = DARK, transp = 0.25, life = 2.4 })
		local st = { p = start, open = 0 }
		local function place()
			if not head.Parent then
				return false
			end
			local cf = CFrame.lookAt(st.p + UP * 0.08, st.p + UP * 0.08 + d)
			head.CFrame = cf
			ear1.CFrame = cf * CFrame.new(-1, 0, 1.2) * CFrame.Angles(0, 0, math.pi / 2)
			ear2.CFrame = cf * CFrame.new(1, 0, 1.2) * CFrame.Angles(0, 0, math.pi / 2)
			local o = st.open * 0.6
			jawU.CFrame = cf * CFrame.new(-0.7, 0.01, -1.5) * CFrame.Angles(0, -o, 0) * CFrame.new(0, 0, -1.5)
			jawD.CFrame = cf * CFrame.new(0.7, 0.01, -1.5) * CFrame.Angles(0, o, 0) * CFrame.new(0, 0, -1.5)
			return true
		end
		S.loop(function()
			return place()
		end, 2.4)
		S.say(u.model, "AUUU!", cF, 0.7)
		S.warn(lock, 3.4, 0.7, cF)
		S.anim(0.6, function(a)
			st.p = start:Lerp(lock - d * 4, S.ease.out(a))
			st.open = a
		end)
		local function bite(n)
			S.anim(0.12, function(a)
				st.open = 1 - a
			end, function()
				if not u.alive then
					return
				end
				S.show("label", lock + UP * (3 + n), { tx = "GNAM!", c = cF })
				S.fx("bite", { pos = lock + UP })
				S.hit(u, lock, 3.4, 5 * k, { knock = 8 + n * 8, burn = 2, fx = item.fx, bag = w })
				S.anim(0.25, function(a)
					st.open = a
				end)
			end)
		end
		S.seq({
			{ 0.6, function()
				bite(1)
			end },
			{ 1.15, function()
				bite(2)
			end },
			{ 1.6, function()
				S.fx("poof", { pos = st.p + UP, r = 3, c = DARK })
				S.fade(head, 0.4)
				S.fade(ear1, 0.4)
				S.fade(ear2, 0.4)
				S.fade(jawU, 0.4)
				S.fade(jawD, 0.4)
			end },
		})
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if w and (w.n or 1) % 6 == 1 then
				puppet(ps, item, w)
			end
		end,
	}
end
