-- HEADBANGING (stella K, aura): scuoti la testa e chi ti sta vicino resta stordito, come sempre. In piu'
-- fai PITTURA ROCK coi capelli: ti spuntano tre ciocche lunghe con le punte intinte nella vernice rossa e
-- a ogni colpo di testa una grossa macchia vola fino al nemico, "SCIAC!" (il cerchio dice dove cade). Al
-- quarto colpo, il piu' forte, la macchia gigante lo centra in pieno, attorno gli scatta una CORNICE d'oro
-- come a un quadro e lui vola via stordito: "ARTE ROCK!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local BLACK = Color3.fromRGB(30, 28, 34)
	local RED = Color3.fromRGB(235, 40, 50)
	local GOLD = Color3.fromRGB(245, 195, 60)

	local function paint(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local cH = item.colors[1] or BLACK
		local cP = item.colors[2] or RED
		local c = G.fxColor(item.fx, cP)
		local h = (u.model and S.height(u.model)) or 5
		local L = 3.4
		local locks, tips = {}, {}
		for i = 1, 3 do
			locks[i] = S.part({ size = Vector3.new(0.4, 2.6, 0.4), color = cH, mat = "Fabric", life = L })
			tips[i] = S.part({ size = Vector3.new(0.5, 0.6, 0.5), color = cP, neon = true, transp = 1, life = L })
		end
		-- swing: 0 ciocche giu' dietro, 2.4 frustate in avanti
		local st = { swing = -0.3, d = S.dir(u, ps.aim) }
		S.loop(function()
			if not (locks[1].Parent and u.alive) then
				return false
			end
			local head = S.ground(G.pos(u)) + UP * (h * 0.9)
			local F = S.face(head, st.d)
			for i = 1, 3 do
				local cf = F * CFrame.new((i - 2) * 0.45, 0, 0.35) * CFrame.Angles(st.swing + (i - 2) * 0.08, 0, 0) * CFrame.new(0, -1.3, 0)
				locks[i].CFrame = cf
				tips[i].CFrame = cf * CFrame.new(0, -1.4, 0)
			end
			return true
		end, L)
		local can = S.part({ shape = "Cylinder", size = Vector3.new(1.4, 1.6, 1.6), color = cP, mat = "Metal", life = 0.9,
			cf = CFrame.new(S.ground(G.pos(u)) + st.d * 2 + UP * 0.7) * CFrame.Angles(0, 0, math.pi / 2) })
		S.say(u.model, "VERNICE!", cP, 0.5)
		local function nod(t, big)
			S.anim(t * 0.35, function(a)
				st.swing = -0.3 - 0.6 * a
			end, function()
				S.anim(t * 0.25, function(a)
					st.swing = -0.9 + (big and 3.3 or 2.7) * S.ease.out(a)
				end, function()
					S.anim(t * 0.4, function(a)
						st.swing = (big and 2.4 or 1.8) * (1 - a) - 0.3 * a
					end)
				end)
			end)
		end
		-- una macchia: avviso dove cadra', vola ad arco dalle punte e si spiaccica
		local function splat(at, size, dmg, opts, word)
			local e = S.enemy(u, 50)
			local P = S.ground(e and G.pos(e) or (G.pos(u) + st.d * 14))
			local dd = G.flatDir(G.pos(u), P)
			if dd.Magnitude > 0.1 then
				st.d = dd
			end
			S.warn(P, size, 0.6, c)
			G.after(0.15, function()
				if not u.alive then
					return
				end
				nod(0.4, size > 4)
				local from = S.ground(G.pos(u)) + UP * (h + 1.5) + st.d
				local blob = S.part({ shape = "Ball", size = Vector3.new(1, 1, 1) * (size * 0.4), color = cP, life = 1, cf = CFrame.new(from) })
				S.fly(blob, from, P + UP * 0.5, 0.45, 5, function()
					S.remove(blob)
					if not u.alive then
						return
					end
					S.part({ shape = "Cylinder", size = Vector3.new(0.15, size * 1.6, size * 1.6), color = cP, life = L - at,
						cf = CFrame.new(P + UP * 0.08) * CFrame.Angles(0, 0, math.pi / 2) })
					S.show("label", P + UP * (size > 4 and 6 or 4), { tx = word, c = cP, size = size > 4 and 1.4 or 0.8 })
					S.show("props", P + UP, { mode = "ball", c = cP, n = size > 4 and 10 or 5, r = size, size = 0.35 })
					opts.fx = item.fx
					opts.bag = bag
					local _, list = S.hit(u, P, size, dmg * k, opts)
					if size > 4 then
						-- la cornice d'oro scatta attorno al "quadro"
						for j = 1, 4 do
							local side = (j <= 2) and 1 or 0
							local s = (j % 2 == 0) and 1 or -1
							local off = side == 1 and Vector3.new(s * size, 0, 0) or Vector3.new(0, 0, s * size)
							local bar = S.part({ size = side == 1 and Vector3.new(0.6, 0.7, size * 2 + 0.6) or Vector3.new(size * 2 + 0.6, 0.7, 0.6),
								color = GOLD, mat = "Metal", life = 1.2 })
							S.anim(0.2, function(a)
								bar.CFrame = CFrame.new(P + UP * 0.35 + off * (2.2 - 1.2 * S.ease.back(a)))
							end, function()
								S.fade(bar, 0.6)
							end)
						end
						S.show("glyphs", P + UP * 2, { tx = "!?", c = GOLD, n = 6, mode = "burst" })
						for i = 1, #(list or {}) do
							S.status(list[i].u, "slow", 1.5, 1, u)
						end
					end
				end)
			end, "headbanging macchia")
		end
		S.seq({
			{ 0.2, function()
				S.fade(can, 0.5)
				S.show("props", can.Position + UP, { mode = "ball", c = cP, n = 4, size = 0.3 })
				for i = 1, 3 do
					tips[i].Transparency = 0
				end
			end },
			{ 0.4, function()
				S.say(u.model, "UN!", c, 0.4)
				splat(0.4, 3.2, 2.5, { knock = 2, slow = 1 }, "SCIAC!")
			end },
			{ 0.95, function()
				S.say(u.model, "DUE!", c, 0.4)
				splat(0.95, 3.2, 2.5, { knock = 2, slow = 1 }, "SCIAC!")
			end },
			{ 1.5, function()
				S.say(u.model, "TRE!", c, 0.4)
				splat(1.5, 3.2, 2.5, { knock = 2, slow = 1 }, "SCIAC!")
			end },
			{ 2.05, function()
				S.say(u.model, "E... QUATTRO!", c, 0.6)
				splat(2.05, 4.6, 7, { knock = 10, up = 18, stun = 1 }, "ARTE ROCK!")
			end },
			{ 3.0, function()
				for i = 1, 3 do
					S.fade(locks[i], 0.3)
					S.fade(tips[i], 0.3)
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
				paint(ps, item)
			end, "headbanging")
		end,
	}
end
