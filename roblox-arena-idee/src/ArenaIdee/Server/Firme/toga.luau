-- TOGA (stella S, aura): il discorso solenne che fa perdere il filo a chi ti sta attorno resta. In piu'
-- dietro al nemico si alza un piccolo ANFITEATRO di pietra a semicerchio, con lui proprio al centro della
-- scena. Tu declami "AMICI!" e le gradinate rimandano l'ECO: archi di suono bianchi tornano indietro e si
-- stringono su di lui ("...MICI! ...ICI!", il cerchio e' l'avviso), due volte, e lui gira confuso. Alla
-- fine "HO DETTO!": tutte le gradinate rimbombano insieme e il gran finale lo sbalza via.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local STONE = Color3.fromRGB(225, 215, 195)
	local WINE = Color3.fromRGB(140, 30, 50)
	local ECHO = Color3.fromRGB(255, 255, 240)
	local NA, NE = 5, 7

	local function go(ps, item)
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
		local cS = item.colors[1] or STONE
		local cW = item.colors[2] or WINE
		local c = G.fxColor(item.fx, cW)
		local P = S.ground(G.pos(e))
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.1 then
			d = S.dir(u, ps.aim)
		end
		local side = Vector3.new(-d.Z, 0, d.X)
		local L = 3.6
		local steps, info, arcs = {}, {}, {}
		for tier = 1, 3 do
			for j = 1, NA do
				local al = math.rad(-80 + 40 * (j - 1))
				local dv = d * math.cos(al) + side * math.sin(al)
				local h = 1.2 * tier
				steps[#steps + 1] = S.part({ size = Vector3.new(3.8 + tier * 0.8, h, 1.7), color = (tier == 1) and cW or cS, mat = "Marble", life = L })
				info[#info + 1] = { p = P + dv * (6 + 1.7 * tier), h = h }
			end
		end
		for i = 1, NE do
			arcs[i] = S.part({ size = Vector3.new(0.3, 0.3, 1.8), color = ECHO, neon = true, transp = 1, life = L })
		end
		-- rise = gradinate che salgono, echo = raggio dell'eco (nil = spento), glow = rimbombo finale
		local st = { rise = 0, echo = nil, glow = 0 }
		S.loop(function(dt, t)
			if not steps[1].Parent then
				return false
			end
			for i = 1, #steps do
				local f = info[i]
				local h = math.max(0.1, f.h * st.rise)
				local jig = st.glow * math.sin(t * 50 + i) * 0.12
				local pos = f.p + UP * (h / 2 + jig)
				steps[i].Size = Vector3.new(steps[i].Size.X, h, 1.7)
				steps[i].CFrame = CFrame.lookAt(pos, Vector3.new(P.X, pos.Y, P.Z))
			end
			for i = 1, NE do
				if st.echo then
					local al = math.rad(-90 + 180 * (i - 1) / (NE - 1))
					local dv = d * math.cos(al) + side * math.sin(al)
					local p = P + dv * st.echo + UP * (2 + st.echo * 0.25)
					arcs[i].Transparency = 0.1
					arcs[i].Size = Vector3.new(0.3, 0.3, 0.6 + st.echo * 0.35)
					arcs[i].CFrame = CFrame.lookAt(p, p + dv:Cross(UP))
				else
					arcs[i].Transparency = 1
				end
			end
			return u.alive
		end, L)
		S.anim(0.45, function(a)
			st.rise = S.ease.back(a)
		end)
		S.shake(P + d * 7, 0.4)
		local function echo(t0, shout, back, dmg)
			S.seq({
				{ t0, function()
					S.say(u.root, shout, cW, 0.7)
				end },
				{ t0 + 0.25, function()
					S.warn(P, 3.5, 0.6, c)
					S.show("label", P + d * 8 + UP * 6, { tx = back, c = ECHO, size = 0.8 })
					S.anim(0.6, function(a)
						st.echo = 10 * (1 - a) + 0.6
					end, function()
						st.echo = nil
					end)
				end },
				{ t0 + 0.85, function()
					if not u.alive then
						return
					end
					local _, list = S.hit(u, P, 3.5, dmg, { knock = 0, fx = item.fx, bag = bag })
					for i = 1, #(list or {}) do
						S.status(list[i].u, "confuse", 1, 1, u)
					end
					S.show("glyphs", P + UP * 4, { tx = "?", c = ECHO, mode = "orbit", n = 6, dur = 0.8 })
				end },
			})
		end
		echo(0.25, "AMICI!", "...MICI! ...ICI!", 3 * k)
		echo(1.15, "ASCOLTATEMI!", "...TATEMI! ...EMI!", 3 * k)
		S.seq({
			{ 2.1, function()
				S.say(u.root, "HO DETTO!", cW, 0.8)
				S.warn(P, 4.5, 0.7, c)
				S.anim(0.7, function(a)
					st.glow = a
				end)
			end },
			{ 2.8, function()
				st.glow = 0
				if not u.alive then
					return
				end
				S.show("label", P + UP * 8, { tx = "...DETTO! ...ETTO!", c = cW, size = 1.3 })
				S.show("ring", P + UP * 2, { c = ECHO, r = 7 })
				S.shake(P, 0.8)
				S.hit(u, P, 4.5, 9 * k, { knock = 20, up = 18, fx = item.fx, bag = bag })
			end },
			{ 3.05, function()
				S.anim(0.45, function(a)
					st.rise = 1 - a
				end)
				for i = 1, #steps do
					S.fade(steps[i], 0.5)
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
				go(ps, item)
			end, "toga")
		end,
	}
end
