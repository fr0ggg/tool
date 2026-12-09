-- BLUES (stella K, aura): la musica lenta che ti ridà un po' di vita rubandola a chi ti sta vicino resta.
-- In piu' dietro al nemico spuntano due grosse chiavette d'oro con una CORDA tesa fra loro. Una mano
-- invisibile fa il "BENDING": tira la corda verso di te piano piano, "UUUUH...", e la corda trascina e
-- rallenta chi incontra, e ogni tocco ti cura un poco. Tenuta al massimo vibra tutta ("UUUWAAAH!"), poi
-- viene lasciata andare: "TWAAANG!", la corda schiocca indietro come una fionda e lo spedisce lontano.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local NAVY = Color3.fromRGB(30, 50, 140)
	local GOLD = Color3.fromRGB(240, 190, 60)
	local STRING = Color3.fromRGB(200, 220, 255)

	local function seg(p, a, b)
		p.Size = Vector3.new(0.25, 0.25, math.max(0.1, (b - a).Magnitude))
		p.CFrame = CFrame.lookAt((a + b) / 2, b)
	end

	local function bend(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local e = S.enemy(u, 50)
		local k = S.mul(item)
		local bag = { item = item }
		local cN = item.colors[1] or NAVY
		local cG = item.colors[2] or GOLD
		local c = G.fxColor(item.fx, STRING)
		local A0 = S.ground(G.pos(u))
		local P = S.ground(e and G.pos(e) or (A0 + S.dir(u, ps.aim) * 14))
		local d = G.flatDir(A0, P)
		if d.Magnitude < 0.1 then
			d = S.dir(u, ps.aim)
		end
		local side = Vector3.new(-d.Z, 0, d.X)
		local H = UP * 2.2
		local Q = P + d * 2
		local A, B = Q + side * 7, Q - side * 7
		local life = 3.2
		local pegs = {}
		for i = 1, 2 do
			local at = (i == 1) and A or B
			pegs[i] = {
				post = S.part({ shape = "Cylinder", size = Vector3.new(3, 0.8, 0.8), color = cN, mat = "Metal", life = life }),
				key = S.part({ size = Vector3.new(1.4, 0.9, 0.3), color = cG, mat = "Metal", life = life }),
				at = at,
			}
		end
		local s1 = S.part({ size = Vector3.new(0.25, 0.25, 1), color = c, neon = true, life = life })
		local s2 = S.part({ size = Vector3.new(0.25, 0.25, 1), color = c, neon = true, life = life })
		local st = { M = Q, vib = 0, y = -3 }
		S.loop(function(dt, t)
			if not s1.Parent then
				return false
			end
			local lift = UP * st.y
			for i = 1, 2 do
				local pg = pegs[i]
				pg.post.CFrame = CFrame.new(pg.at + UP * 1.5 + lift) * CFrame.Angles(0, 0, math.pi / 2)
				pg.key.CFrame = CFrame.new(pg.at + UP * 3.4 + lift) * CFrame.Angles(0, t * 2 * ((i == 1) and 1 or -1), 0)
			end
			local m = st.M + H + lift + side * math.sin(t * 60) * st.vib
			seg(s1, A + H + lift, m)
			seg(s2, m, B + H + lift)
			return t < life - 0.1
		end, life)
		S.anim(0.3, function(a)
			st.y = -3 * (1 - S.ease.out(a))
		end)
		S.warn(P, 4.2, 1.6, cN)
		S.show("glyphs", P + UP * 3, { tx = "♪", c = cN, n = 5, mode = "rise" })
		S.say(u.model, "UUUUH...", cN, 0.9)
		local back = Q - d * 7
		S.seq({
			{ 0.55, function()
				if not u.alive then
					return
				end
				local seen = {}
				local prev = st.M
				S.anim(1, function(a)
					st.M = Q:Lerp(back, S.ease.inOut(a))
					if u.alive then
						local hits = S.sweep(u, prev + H, st.M + H, 1.4, 2 * k, { knock = 0, slow = 1.6, fx = item.fx, bag = bag }, seen)
						if #hits > 0 then
							G.heal(u, 4 * #hits, u)
							S.fx("heal", { amt = 4, pos = G.pos(u) })
						end
					end
					prev = st.M
				end)
			end },
			{ 1.6, function()
				if not u.alive then
					return
				end
				st.vib = 0.18
				S.say(u.model, "UUUWAAAH!", cG, 0.6)
				S.warn(Q - d * 3, 5, 0.6, Color3.fromRGB(255, 80, 60))
			end },
			{ 2.2, function()
				st.vib = 0
				S.anim(0.1, function(a)
					st.M = back:Lerp(Q + d * 3, a)
				end, function()
					st.vib = 0.6
					S.anim(0.6, function(a)
						st.M = (Q + d * 3):Lerp(Q, a)
						st.vib = 0.6 * (1 - a)
					end)
				end)
				if not u.alive then
					return
				end
				S.show("label", Q + UP * 6, { tx = "TWAAANG!", c = cG, size = 1.4 })
				S.show("ring", Q + H, { c = c, r = 5, dur = 0.35 })
				S.line(u, back + UP, Q + d * 2 + UP, 2.6, 8 * k, { knock = 28, up = 10, fx = item.fx, bag = bag })
			end },
			{ 2.75, function()
				S.fade(s1, 0.4)
				S.fade(s2, 0.4)
				for i = 1, 2 do
					S.fade(pegs[i].post, 0.4)
					S.fade(pegs[i].key, 0.4)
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
				bend(ps, item)
			end, "blues")
		end,
	}
end
