-- BENDA DA PIRATA (stella P, buff): il furto di vita resta. In piu' fra te e il nemico spuntano due paletti
-- di legno e la BENDA gigante diventa una fionda: l'elastico si tende, "TIRA... TIRA..." (il cerchio e'
-- l'avviso), poi "SCIAF!" la benda gli schiocca addosso. Da lui volano via tre cuoricini che tornano a te e
-- ti curano: "BOTTINO!". La benda torna sull'elastico e fa il bis, ancora piu' forte: "STRA-SCIAF!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local BLACK = Color3.fromRGB(25, 25, 30)
	local WOOD = Color3.fromRGB(150, 105, 60)
	local HEART = Color3.fromRGB(255, 80, 110)
	local GOLD = Color3.fromRGB(240, 195, 60)

	local function bar(p, a, b)
		local len = (b - a).Magnitude
		if len < 0.05 then
			return
		end
		p.Size = Vector3.new(len, 0.18, 0.18)
		p.CFrame = CFrame.lookAt((a + b) / 2, b) * CFrame.Angles(0, math.pi / 2, 0)
	end

	local function sling(ps, item)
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
		local cB = item.colors[1] or BLACK
		local c = G.fxColor(item.fx, HEART)
		local P = S.ground(G.pos(e))
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.1 then
			d = S.dir(u, ps.aim)
		end
		local side = Vector3.new(-d.Z, 0, d.X)
		local L = 3.4
		local M = S.ground(P - d * 6) + UP * 3
		local tops = { M + side * 2.6, M - side * 2.6 }
		for i = 1, 2 do
			S.part({ size = Vector3.new(0.5, 3.4, 0.5), cf = CFrame.new(tops[i] - UP * 1.6), color = WOOD, mat = "Wood", life = L })
		end
		local bands = { S.part({ color = cB, life = L }), S.part({ color = cB, life = L }) }
		local patch = S.part({ shape = "Ball", size = Vector3.new(2.6, 1.9, 0.6), color = cB, life = L })
		local stitch = S.part({ size = Vector3.new(1.6, 0.15, 0.1), color = GOLD, neon = true, life = L })
		local st = { pos = M }
		S.loop(function(dt, t)
			if not patch.Parent then
				return false
			end
			local cf = CFrame.lookAt(st.pos, st.pos + d)
			patch.CFrame = cf
			stitch.CFrame = cf * CFrame.new(0, 0, -0.32)
			bar(bands[1], tops[1], st.pos)
			bar(bands[2], tops[2], st.pos)
			return u.alive
		end, L)
		-- un tiro della fionda: tira indietro, molla, schiocca
		local function shot(t0, dmg, word)
			G.after(t0, function()
				if not patch.Parent then
					return
				end
				S.say(M + UP * 2, "TIRA... TIRA...", cB, 0.7)
				S.warn(P, 3.8, 0.8, c)
				local from = st.pos
				S.anim(0.7, function(a)
					st.pos = from:Lerp(M - d * 3.5, S.ease.out(a))
				end)
			end, "benda tira")
			G.after(t0 + 0.8, function()
				if not (patch.Parent and u.alive) then
					return
				end
				local from = st.pos
				S.anim(0.15, function(a)
					st.pos = from:Lerp(P + UP * 2.5, a)
				end, function()
					S.show("label", P + UP * 6, { tx = word, c = cB, size = 1.2 })
					S.fx("hit", { amt = math.floor(dmg * k), c = c, pos = P + UP * 3 })
					local n = S.hit(u, P, 3.8, dmg * k, { knock = 14, stun = 0.4, fx = item.fx, bag = bag })
					if n > 0 then
						for i = 1, 3 do
							local h = S.part({ shape = "Ball", size = Vector3.new(0.8, 0.8, 0.8), color = HEART, neon = true, life = 1.2 })
							S.fly(h, P + UP * 3 + side * (i - 2), G.pos(u) + UP * 2, 0.5 + i * 0.1, 4, function()
								S.remove(h)
								if u.alive then
									G.heal(u, 2 * k, u)
								end
							end)
						end
						S.say(G.pos(u) + UP * 5, "BOTTINO!", HEART, 0.6)
					end
					S.anim(0.35, function(a)
						st.pos = (P + UP * 2.5):Lerp(M, S.ease.back(a))
					end)
				end)
			end, "benda schiocca")
		end
		S.say(M + UP * 2.5, "OCCHIO!", GOLD, 0.6)
		shot(0.2, 6, "SCIAF!")
		shot(1.6, 9, "STRA-SCIAF!")
		G.after(3, function()
			S.fade(patch, 0.3)
			S.fade(stitch, 0.3)
			S.fade(bands[1], 0.3)
			S.fade(bands[2], 0.3)
		end, "benda via")
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			G.after(0.15, function()
				sling(ps, item)
			end, "benda_pirata")
		end,
	}
end
