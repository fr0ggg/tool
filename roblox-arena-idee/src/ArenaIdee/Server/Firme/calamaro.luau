-- CALAMARO (stella F, aura): la nuvola d'inchiostro resta. In piu' un calamaro ti sale sulla schiena,
-- gonfia il mantello e prende la mira: a terra si accende la striscia scura verso il nemico. "SPLOOSH!":
-- spara un getto d'inchiostro dritto davanti (chi c'e' sotto resta al buio per un attimo) e la spinta a
-- reazione ti fa schizzare all'indietro, lasciando per terra una scia di macchie nere.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local INK = Color3.fromRGB(25, 20, 40)
	local PINK = Color3.fromRGB(255, 175, 195)
	local WHITE = Color3.fromRGB(250, 250, 250)

	local function jet(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local cs = item.colors[1] or PINK
		local ci = G.fxColor(item.fx, INK)
		local L = 22 * math.clamp(item.size or 1, 0.8, 1.4)
		-- il calamaro: mantello, pinna, occhioni e quattro tentacoli che ondeggiano
		local body = S.part({ size = Vector3.new(1.4, 2.8, 1.4), color = cs, life = 2.4 })
		local fin = S.part({ shape = "Wedge", size = Vector3.new(2.4, 0.9, 0.3), color = cs, life = 2.4 })
		local eyes = {}
		for i = 1, 2 do
			eyes[i] = S.part({ shape = "Ball", size = Vector3.new(0.6, 0.6, 0.6), color = WHITE, life = 2.4 })
		end
		local arms = {}
		for i = 1, 4 do
			arms[i] = S.part({ size = Vector3.new(0.25, 1.6, 0.25), color = cs, life = 2.4 })
		end
		local puff, aimDir, t0 = 0, nil, G.now()
		S.loop(function()
			if not (u.alive and u.root and body.Parent) then
				return false
			end
			local cf = u.root.CFrame * CFrame.new(0, 1.2, 1.4)
			if aimDir then
				-- si gira con i tentacoli verso il bersaglio
				cf = CFrame.lookAt(cf.Position, cf.Position + aimDir) * CFrame.Angles(-math.pi / 2, 0, 0)
			end
			local t = G.now() - t0
			local w = 1.4 + puff * 0.9
			body.Size = Vector3.new(w, 2.8, w)
			body.CFrame = cf
			fin.CFrame = cf * CFrame.new(0, 1.7, 0)
			eyes[1].CFrame = cf * CFrame.new(-0.5, -0.4, -w / 2)
			eyes[2].CFrame = cf * CFrame.new(0.5, -0.4, -w / 2)
			for i = 1, 4 do
				local sw = math.sin(t * 9 + i) * 0.4
				arms[i].CFrame = cf * CFrame.new((i - 2.5) * 0.35, -2.1, 0) * CFrame.Angles(sw, 0, 0)
			end
			return true
		end, 2.5)
		S.say(u.model, "GLU GLU!", cs, 0.7)
		local A, dir
		S.seq({
			{ 0.25, function()
				if not u.alive then
					return
				end
				local e = S.enemy(u, 40)
				dir = e and G.flatDir(G.pos(u), G.pos(e)) or S.dir(u, ps.aim)
				aimDir = dir
				A = S.ground(G.pos(u))
				local strip = S.part({ size = Vector3.new(3, 0.15, L), cf = S.face(A + dir * (L / 2) + UP * 0.1, dir), color = ci, neon = true, transp = 0.5, life = 0.75 })
				S.fade(strip, 0.7)
				S.warn(A + dir * (L * 0.6), 4, 0.7, ci)
				S.anim(0.7, function(a)
					puff = S.ease.out(a)
				end)
			end },
			{ 0.95, function()
				if not (u.alive and A) then
					return
				end
				puff = 0
				local a, b = A + UP * 2.5, A + dir * L + UP * 2.5
				S.fx("line", { big = true, c = ci, from = a, to = b, w = 2.5 })
				S.show("label", A + dir * 6 + UP * 5, { tx = "SPLOOSH!", c = ci })
				local hits = S.sweep(u, a, b, 3.5, 10 * k, { knock = 30, stun = 0.8, fx = item.fx, bag = bag }, {})
				for i = 1, #hits do
					local v = hits[i]
					S.show("tint", v, { c = INK, dur = 0.9 })
					S.say(v.model, "INCHIOSTRATO!", WHITE, 0.8)
				end
				-- spinta a reazione: indietro, con le macchie per terra
				G.motion(u, "dash", -dir * 55, 0.3)
				for i = 1, 4 do
					G.after(i * 0.08, function()
						if u.alive then
							local blot = S.part({ shape = "Cylinder", size = Vector3.new(0.15, 2.4, 2.4), cf = CFrame.new(S.ground(G.pos(u)) + UP * 0.08) * CFrame.Angles(0, 0, math.pi / 2), color = ci, life = 2.6 })
							G.after(1.8, function()
								if blot.Parent then
									S.fade(blot, 0.7)
								end
							end, "macchia")
						end
					end, "scia")
				end
			end },
			{ 1.6, function()
				S.say(body, "PFIU!", cs, 0.6)
				S.fade(body, 0.5)
				S.fade(fin, 0.5)
				for i = 1, 4 do
					S.fade(arms[i], 0.5)
				end
				S.remove(eyes[1], 0.3)
				S.remove(eyes[2], 0.3)
			end },
		})
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			jet(ps, item)
		end,
	}
end
