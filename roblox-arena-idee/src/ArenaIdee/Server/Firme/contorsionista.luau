-- CONTORSIONISTA (stella I, transform): ti pieghi come un elastico e i colpi ti passano attraverso, come
-- sempre. In piu' ai due lati del nemico spuntano due paletti e le tue BRACCIA DI GOMMA ci arrivano e si
-- tendono tra l'uno e l'altro, proprio davanti a lui, come la corda gigante di una chitarra: "ACCORDO...".
-- Tiri indietro la corda (il cerchio e' l'avviso) e la lasci: "TWANG!", vibra avanti e indietro e gli
-- passa addosso piu' volte. L'ultima pizzicata e' la piu' forte: "DOOOING!", e lui vola via.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local PINK = Color3.fromRGB(255, 120, 190)
	local VIOLET = Color3.fromRGB(150, 80, 220)
	local N = 7
	local NS = 9

	local function guitar(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local e = S.enemy(u, 40)
		if not e then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local cols = { item.colors[1] or PINK, item.colors[2] or VIOLET }
		local c = G.fxColor(item.fx, cols[1])
		local P = S.ground(G.pos(e))
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.1 then
			d = S.dir(u, ps.aim)
		end
		local side = Vector3.new(-d.Z, 0, d.X)
		local T = 3.3
		local posts = {}
		for s = 1, 2 do
			local sg = (s == 1) and 1 or -1
			posts[s] = S.part({ size = Vector3.new(0.6, 4, 0.6), color = cols[2], life = T, cf = CFrame.new(P + side * sg * 5.5 + UP * 2) })
			S.fx("spawn", { c = cols[2], pos = P + side * sg * 5.5, r = 1.5 })
		end
		local arms, str = {}, {}
		for s = 1, 2 do
			arms[s] = {}
			for i = 1, N do
				arms[s][i] = S.part({ shape = "Ball", size = Vector3.new(0.7, 0.7, 0.7), color = cols[(i + s) % 2 + 1], life = T })
			end
		end
		for i = 1, NS do
			str[i] = S.part({ shape = "Ball", size = Vector3.new(0.6, 0.6, 0.6), color = cols[1], neon = true, transp = 1, life = T })
		end
		-- reach: braccia tese (0..1); amp: spostamento della corda verso di te (+) o via (-); vib: vibrazione
		local st = { reach = 0, amp = 0, vib = 0, on = false }
		S.loop(function(dt, t)
			if not (str[1].Parent and u.alive and u.root) then
				return false
			end
			for s = 1, 2 do
				local sg = (s == 1) and 1 or -1
				local sh = u.root.Position + UP * 1.3 + side * sg * 0.9
				local tip = P + side * sg * 5.5 + UP * 2.6
				for i = 1, N do
					local f = i / N * st.reach
					arms[s][i].Position = sh:Lerp(tip, f) + UP * math.sin(f * math.pi) * 1.2
				end
			end
			local wave = st.amp + st.vib * math.sin(t * 28)
			for i = 1, NS do
				local f = (i - 1) / (NS - 1)
				local bow = math.sin(f * math.pi)
				str[i].Position = (P + side * 5.5):Lerp(P - side * 5.5, f) + UP * 2.6 - d * wave * bow
				str[i].Transparency = st.on and 0 or 1
			end
			return t < T - 0.1
		end, T)
		S.say(u.model, "ACCORDO...", cols[1], 0.8)
		S.anim(0.4, function(a)
			st.reach = S.ease.out(a)
		end, function()
			st.on = true
		end)
		S.warn(P, 3.6, 1.9, c)
		S.seq({
			{ 0.55, function()
				S.anim(0.6, function(a)
					st.amp = 3.5 * S.ease.out(a)
				end)
			end },
			{ 1.25, function()
				if not u.alive then
					return
				end
				st.amp = 0
				st.vib = 2.6
				S.show("label", P + UP * 6, { tx = "TWANG!", c = cols[1], size = 1.2 })
				S.show("glyphs", P + UP * 4, { tx = "~", c = cols[1], n = 4 })
				S.hit(u, P, 3.6, 5 * k, { knock = 6, fx = item.fx, bag = bag })
				S.anim(0.6, function(a)
					st.vib = 2.6 * (1 - a * 0.7)
				end)
			end },
			{ 1.6, function()
				if u.alive then
					S.hit(u, P, 3.6, 2 * k, { knock = 3, slow = 1, fx = item.fx, bag = bag })
				end
			end },
			{ 1.85, function()
				st.vib = 0
				S.warn(P, 4, 0.75, c)
				S.anim(0.5, function(a)
					st.amp = 4.5 * S.ease.out(a)
				end)
			end },
			{ 2.6, function()
				if not u.alive then
					return
				end
				st.amp = -3
				st.vib = 1.5
				S.show("label", P + UP * 7, { tx = "DOOOING!", c = c, size = 1.4 })
				S.show("ring", P + UP, { c = cols[2], r = 5, n = 2 })
				S.shake(P, 0.5)
				S.hit(u, P - d * 1.5, 4, 8 * k, { knock = 26, up = 12, fx = item.fx, bag = bag })
			end },
			{ 2.85, function()
				if u.alive and u.model then
					S.say(u.model, "SDENG!", cols[2], 0.5)
				end
				for i = 1, NS do
					S.fade(str[i], 0.3)
				end
				for s = 1, 2 do
					S.fade(posts[s], 0.3)
					for i = 1, N do
						S.fade(arms[s][i], 0.3)
					end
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
			guitar(ps, item)
		end,
	}
end
