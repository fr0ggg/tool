-- BROCCHIERO (stella J, shield): la parata veloce resta. In piu' per un paio di secondi il brocchiero
-- RIBATTE i proiettili nemici che ti arrivano vicino: "TING!". Poi si stacca dal braccio, vola davanti al
-- nemico e lo "para" a schiaffi: TIC a sinistra, TAC a destra, sempre piu' veloce (il cerchio sotto di lui
-- e' l'avviso), e chiude con una botta dal basso: "SDENG!", che lo fa saltare. Poi torna al tuo braccio.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local STEEL = Color3.fromRGB(190, 195, 205)
	local LEATHER = Color3.fromRGB(140, 90, 50)
	local SPARK = Color3.fromRGB(255, 230, 120)
	local WORDS = { "TIC!", "TAC!", "TIC!" }

	local function parry(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local c1 = item.colors[1] or STEEL
		local c = G.fxColor(item.fx, SPARK)
		-- 1) ribatte i proiettili vicini
		local lastTing = -1
		S.loop(function(dt, t)
			if not (u.alive and u.root) then
				return false
			end
			local list = S.projectiles(u, u.root.Position, 9)
			for i = 1, #list do
				local p = list[i]
				if p.pos then
					if t - lastTing > 0.25 then
						lastTing = t
						S.show("label", p.pos + UP, { tx = "TING!", c = c, size = 0.7 })
						S.show("sparkle", p.pos, { c = c, n = 5 })
					end
					S.absorb(p)
				end
			end
			return t < 2.4
		end, 2.5)
		local e = S.enemy(u, 45)
		if not e then
			return
		end
		-- 2) lo scudo vola dal nemico e lo prende a schiaffi
		local disc = S.part({ shape = "Cylinder", size = Vector3.new(0.35, 2.6, 2.6), color = c1, mat = "Metal", life = 3.4 })
		local boss = S.part({ shape = "Ball", size = Vector3.new(0.9, 0.9, 0.9), color = item.colors[2] or LEATHER, mat = "Metal", life = 3.4 })
		local st = { s = 0, tilt = 0, lift = 0, follow = false }
		local function spot()
			local ep = G.pos(e)
			local d = G.flatDir(ep, G.pos(u))
			if d.Magnitude < 0.1 then
				d = Vector3.new(0, 0, 1)
			end
			local side = Vector3.new(-d.Z, 0, d.X)
			return ep + d * 1.8 + side * st.s + UP * (0.5 + st.lift), d
		end
		S.loop(function()
			if not (disc.Parent and e.alive) then
				S.remove(disc)
				S.remove(boss)
				return false
			end
			if st.follow then
				local p, d = spot()
				local cf = CFrame.lookAt(p, p + d) * CFrame.Angles(st.tilt, st.s * 0.25, 0)
				disc.CFrame = cf * CFrame.Angles(0, math.pi / 2, 0)
				boss.CFrame = cf * CFrame.new(0, 0, -0.25)
			end
			return true
		end, 3.4)
		S.say(u.model, "VAI, ROTELLA!", c1, 0.7)
		local p0 = spot()
		S.fly(disc, u.root.Position + UP * 1.5, p0, 0.4, 2, function()
			st.follow = true
		end, 3)
		S.warn(S.ground(G.pos(e)), 3, 0.7, c)
		local function slap(i)
			if not (u.alive and e.alive and disc.Parent) then
				return
			end
			local to = (i % 2 == 1) and 1.6 or -1.6
			local from = st.s
			S.anim(0.12, function(a)
				st.s = from + (to - from) * a
			end)
			S.hitOne(u, e, 3 * k, { knock = 5, fx = item.fx, bag = bag })
			S.show("label", G.pos(e) + UP * 4, { tx = WORDS[i], c = c1, size = 0.7 + i * 0.1 })
		end
		S.seq({
			{ 1.1, function() slap(1) end },
			{ 1.45, function() slap(2) end },
			{ 1.7, function() slap(3) end },
			{ 1.75, function()
				if e.alive then
					S.warn(S.ground(G.pos(e)), 3, 0.55, c)
				end
			end },
			{ 2.3, function()
				if not (u.alive and e.alive and disc.Parent) then
					return
				end
				-- botta dal basso
				st.s = 0
				S.anim(0.15, function(a)
					st.lift = -1.5 + a * 4
					st.tilt = -a * 1.2
				end)
				S.hitOne(u, e, 7 * k, { up = 20, knock = 8, stun = 0.4, fx = item.fx, bag = bag })
				S.show("label", G.pos(e) + UP * 6, { tx = "SDENG!", c = c, size = 1.2 })
				S.shake(G.pos(e), 0.5)
			end },
			{ 2.6, function()
				st.follow = false
				if disc.Parent and u.alive and u.root then
					S.fly(disc, disc.Position, u.root.Position + UP * 1.5, 0.4, 2, function()
						S.remove(disc)
					end, 3)
					S.fade(boss, 0.2)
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
			parry(ps, item)
		end,
	}
end
