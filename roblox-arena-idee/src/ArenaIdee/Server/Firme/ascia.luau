-- ASCIA (stella B, arma): i colpi normali restano. Ogni terzo colpo lanci l'ascia legata a una corda:
-- gira come una ruota, colpisce il primo nemico, rimbalza sul secondo (o di lato) e si pianta per terra
-- tremando. "TIRA!": la corda si tende, la riga del ritorno si accende e l'ascia torna in mano
-- falciando chi sta sul percorso.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local ROPE = Color3.fromRGB(190, 150, 90)
	local SPARK = Color3.fromRGB(255, 200, 120)

	local function hideHeld(ps)
		local held = ps.held
		if not (held and held.Parent) then
			return nil
		end
		local saved = {}
		for _, d in ipairs(held:GetDescendants()) do
			if d:IsA("BasePart") then
				saved[#saved + 1] = { d, d.Transparency }
				d.Transparency = 1
			end
		end
		return saved
	end
	local function showHeld(saved)
		if saved then
			for i = 1, #saved do
				if saved[i][1].Parent then
					saved[i][1].Transparency = saved[i][2]
				end
			end
		end
	end

	local function throw(ps, item, w)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return false
		end
		local k = S.mul(item)
		local sz = math.clamp(item.size or 1, 0.7, 2)
		local c = G.fxColor(item.fx, SPARK)
		local dir = S.dir(u, ps.aim)
		local side = Vector3.new(-dir.Z, 0, dir.X)
		local opts = { bag = w, fx = item.fx, knock = 35 }
		item.ready = math.max(item.ready or 0, G.now() + 2.6)

		-- i due punti: primo nemico davanti, poi un secondo vicino a lui (o di lato)
		local e1 = S.enemy(u, 30)
		local p1 = e1 and G.pos(e1) or (G.pos(u) + dir * 16)
		if (p1 - G.pos(u)).Magnitude > 30 then
			p1 = G.pos(u) + dir * 16
		end
		local p2 = p1 + side * 8 + dir * 3
		local near = G.targets(u.team, p1, 14)
		for i = 1, #near do
			if near[i].u ~= e1 then
				p2 = G.pos(near[i].u)
				break
			end
		end
		p1 = S.ground(p1) + UP * 1.5
		p2 = S.ground(p2) + UP * 1.5

		S.say(u.model, "VAI, ASCIA!", c, 0.7)
		S.fx("line", { from = G.pos(u), to = p1, c = c, w = 0.3 })
		S.warn(S.ground(p1), 3 * sz, 0.65, c)
		S.warn(S.ground(p2), 3 * sz, 1.0, c)

		local saved = hideHeld(ps)
		local axe = S.prop("axe", "", { item.colors[1], item.colors[2] or item.colors[1] }, 3.2 * sz)
		local rope = S.part({ size = Vector3.new(0.15, 0.15, 1), color = ROPE, mat = "Fabric", life = 5 })
		local axePos = G.pos(u) + UP
		local spin = 0
		local planted = false
		local done = false
		S.place(axe, CFrame.new(axePos))

		-- la corda segue sempre l'ascia (dalla mano)
		S.loop(function(dt)
			if done or not (axe.Parent and rope.Parent and u.alive and u.root) then
				S.remove(rope)
				if axe.Parent and not done then
					S.remove(axe)
				end
				showHeld(saved)
				return false
			end
			local hand = u.root.Position + UP * 0.6
			local d = axePos - hand
			local l = math.max(0.2, d.Magnitude)
			rope.Size = Vector3.new(0.15, 0.15, l)
			rope.CFrame = CFrame.lookAt(hand + d / 2, axePos)
			if not planted then
				spin = spin + dt * 22
			end
			return true
		end, 5)

		-- vola da a a b girando come una ruota
		local function wheel(a, b, time, fin)
			local fdir = G.flatDir(a, b)
			S.anim(time, function(t)
				if axe.Parent then
					axePos = a:Lerp(b, t) + UP * (2 * 4 * t * (1 - t))
					S.place(axe, S.face(axePos, fdir) * CFrame.Angles(-spin, 0, 0))
				end
			end, fin)
		end

		S.seq({
			{ 0.6, function()
				if not (axe.Parent and u.alive) then
					return
				end
				wheel(G.pos(u) + UP, p1, 0.35, function()
					if not axe.Parent then
						return
					end
					S.hit(u, p1, 3 * sz, 9 * k, opts)
					S.show("label", p1, { tx = "TONK!", c = c })
					S.fx("hit", { pos = p1, c = c })
					wheel(p1, p2, 0.3, function()
						if not axe.Parent then
							return
						end
						S.hit(u, p2, 3 * sz, 7 * k, opts)
						-- si pianta per terra, tremando
						planted = true
						local g = S.ground(p2)
						axePos = g + UP * 0.6
						local fdir = G.flatDir(p1, p2)
						S.fx("thud", { pos = g, r = 2.5 })
						S.say(g + UP * 2, "SDENG!", c, 0.8)
						S.anim(0.4, function(t)
							if axe.Parent then
								local wob = math.sin(t * 40) * (1 - t) * 0.25
								S.place(axe, S.face(axePos, fdir) * CFrame.Angles(-2.3 + wob, 0, 0))
							end
						end)
					end)
				end)
			end },
			-- "TIRA!": la riga del ritorno
			{ 1.45, function()
				if not (axe.Parent and u.alive and u.root) then
					return
				end
				S.say(u.model, "TIRA!", c, 0.7)
				rope.Color = c
				S.fx("line", { from = axePos, to = u.root.Position, c = c, w = 0.4 })
				S.warn(S.ground((axePos + u.root.Position) / 2), 3, 0.55, c)
			end },
			-- il ritorno falcia il percorso
			{ 2.0, function()
				if not (axe.Parent and u.alive and u.root) then
					return
				end
				planted = false
				local from = axePos
				local seen = {}
				local prev = from
				S.anim(0.45, function(t)
					if not (axe.Parent and u.alive and u.root) then
						return
					end
					local hand = u.root.Position + UP * 0.6
					axePos = from:Lerp(hand, S.ease.inOut(t))
					S.place(axe, S.face(axePos, G.flatDir(axePos, hand)) * CFrame.Angles(spin, 0, 0))
					local hits = S.sweep(u, prev, axePos, 2.2 * sz, 6 * k, opts, seen)
					for i = 1, #hits do
						S.fx("hit", { pos = G.pos(hits[i]), c = c })
					end
					prev = axePos
				end, function()
					done = true
					S.remove(axe)
					S.remove(rope)
					showHeld(saved)
					if u.alive and u.model then
						S.say(u.model, "ECCOLA!", c, 0.6)
					end
				end)
			end },
		})
		return true
	end

	return {
		route = "weapon",
		replaceUse = function(ps, item, w)
			if not w or (w.n or 0) % 3 ~= 2 then
				return false
			end
			return throw(ps, item, w)
		end,
	}
end
