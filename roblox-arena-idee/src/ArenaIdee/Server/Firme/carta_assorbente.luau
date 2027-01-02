-- CARTA ASSORBENTE (stella S, buff): una parte di ogni colpo che dai torna a te come vita, come sempre. In
-- piu' accanto al nemico compare un bicchierone di succo di mirtillo che si rovescia, "OPS!": "SPLASH!", la
-- pozza gli schizza addosso e lo fa scivolare (il cerchio e' l'avviso). Da te parte un ROTOLO di carta da
-- cucina che si srotola fino alla pozza, e la carta beve: la macchia blu risale foglio dopo foglio fino a
-- te ("ASSORBE TUTTO!") e ogni foglio ti ridà un po' di vita. Alla fine l'ultimo foglio, zuppo e
-- pesantissimo, si stacca dal rotolo e si ribalta sul nemico: "STRAP!... SPLAF!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local PAPER = Color3.fromRGB(250, 250, 245)
	local JUICE = Color3.fromRGB(70, 80, 200)
	local GLASS = Color3.fromRGB(210, 235, 255)
	local N = 5

	local function asciuga(ps, item)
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
		local cP = item.colors[1] or PAPER
		local cJ = item.colors[2] or JUICE
		local c = G.fxColor(item.fx, cJ)
		local P = S.ground(G.pos(e))
		local A = S.ground(G.pos(u))
		local d = G.flatDir(A, P)
		if d.Magnitude < 0.1 then
			d = S.dir(u, ps.aim)
		end
		local sd = Vector3.new(-d.Z, 0, d.X)
		local dist = math.max(6, (P - A).Magnitude)
		local start = A + d * 2
		local sl = (dist - 2) / N
		local L = 3.3
		local glass = S.part({ shape = "Cylinder", size = Vector3.new(3.2, 2, 2), color = GLASS, mat = "Glass", transp = 0.4, life = L })
		local puddle = S.part({ shape = "Cylinder", size = Vector3.new(0.15, 1, 1), color = cJ, life = L })
		local roll = S.part({ shape = "Cylinder", size = Vector3.new(3.6, 1.8, 1.8), color = cP, life = L })
		local sheets = {}
		for i = 1, N do
			sheets[i] = S.part({ size = Vector3.new(3.4, 0.1, sl - 0.12), color = cP, transp = 1, life = L })
		end
		local GP = P + sd * 2.6
		-- tip: bicchiere rovesciato; pr: raggio della pozza; out: fogli srotolati; flip: ribaltone dell'ultimo
		local st = { tip = 0, pr = 0, out = 0, flip = 0, stop = false }
		local rot = CFrame.lookAt(Vector3.new(), d)
		S.loop(function(dt, t)
			if st.stop or not roll.Parent then
				return false
			end
			glass.CFrame = CFrame.new(GP + UP * (1.6 - 0.6 * st.tip)) * CFrame.fromAxisAngle(d, -st.tip * math.pi / 2) * CFrame.Angles(0, 0, math.pi / 2)
			local pr = math.max(0.5, st.pr)
			puddle.Size = Vector3.new(0.15, pr * 2, pr * 2)
			puddle.CFrame = CFrame.new(P + UP * 0.08) * CFrame.Angles(0, 0, math.pi / 2)
			puddle.Transparency = st.pr > 0.1 and 0.15 or 1
			roll.CFrame = CFrame.new(start + d * (st.out * (dist - 2)) + UP * 0.9) * rot * CFrame.Angles(st.out * 14, 0, 0)
			for i = 1, N do
				local mid = start + d * ((i - 0.5) * sl) + UP * 0.1
				if i == N and st.flip > 0 then
					local hinge = start + d * (N * sl) + UP * 0.1
					sheets[i].CFrame = CFrame.new(hinge) * rot * CFrame.Angles(-st.flip * math.pi * 0.9, 0, 0) * CFrame.new(0, 0, sl / 2)
				else
					sheets[i].CFrame = CFrame.new(mid) * rot
				end
				sheets[i].Transparency = ((i - 0.5) / N <= st.out) and 0 or 1
			end
			return true
		end, L)
		local bk = Color3.new(cJ.R * 0.8 + 0.2, cJ.G * 0.8 + 0.2, cJ.B * 0.8 + 0.2)
		S.seq({
			{ 0, function()
				S.say(glass, "OPS!", cJ, 0.5)
				S.warn(P, 3.6, 0.6, c)
				S.anim(0.35, function(a)
					st.tip = S.ease.out(a)
				end)
			end },
			{ 0.6, function()
				if not u.alive then
					return
				end
				S.anim(0.3, function(a)
					st.pr = 4.2 * S.ease.out(a)
				end)
				S.show("label", P + UP * 5, { tx = "SPLASH!", c = cJ, size = 1 })
				S.hit(u, P, 3.6, 3 * k, { knock = 4, slow = 1.5, fx = item.fx, bag = bag })
			end },
			{ 0.75, function()
				S.say(roll, "SROTOLA!", cP, 0.5)
				S.anim(0.45, function(a)
					st.out = a
				end)
			end },
			{ 1.25, function()
				S.say(P + UP * 7, "ASSORBE TUTTO!", cJ, 0.8)
				for j = 0, N - 1 do
					local i = N - j
					G.after(0.1 * j, function()
						if not sheets[i].Parent then
							return
						end
						sheets[i].Color = bk
						if u.alive then
							G.heal(u, 2, u)
							S.fx("heal", { amt = 2, pos = G.pos(u) })
						end
					end, "carta beve")
				end
				S.anim(0.5, function(a)
					st.pr = 4.2 * (1 - a)
				end)
			end },
			{ 1.6, function()
				S.warn(P, 3.8, 0.6, c)
				S.say(sheets[N], "ZUPPO...", bk, 0.5)
			end },
			{ 1.95, function()
				S.show("label", P + UP * 5, { tx = "STRAP!", c = cP, size = 0.9 })
			end },
			{ 2.2, function()
				if not u.alive then
					return
				end
				S.anim(0.2, function(a)
					st.flip = a
				end)
				S.show("label", P + UP * 6, { tx = "SPLAF!", c = cJ, size = 1.3 })
				S.fx("pop", { c = cJ, pos = P + UP, r = 3.5 })
				S.hit(u, P, 3.8, 8 * k, { knock = 12, up = 10, slow = 1.5, fx = item.fx, bag = bag })
			end },
			{ 2.75, function()
				st.stop = true
				for _, p in ipairs({ glass, puddle, roll, sheets[1], sheets[2], sheets[3], sheets[4], sheets[5] }) do
					S.fade(p, 0.4)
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
			G.after(0.1, function()
				asciuga(ps, item)
			end, "carta assorbente")
		end,
	}
end
