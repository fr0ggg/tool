-- SPADA LASER (stella A): al primo colpo la lama si accende con un ronzio crescente che ti illumina
-- il viso (cinematica). Ogni fendente alza per un attimo una parata di luce che respinge il prossimo
-- colpo nemico; ogni 4 colpi lanci la spada come un disco di luce rotante che taglia una fila e torna in mano.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local BLUE = Color3.fromRGB(90, 200, 255)

	local function bladeColor(item)
		return item.colors[1] or BLUE
	end

	-- nasconde/mostra la spada in mano (mentre vola)
	local function showHeld(ps, visible, saved)
		local held = ps.held
		if not (held and held.Parent) then
			return saved
		end
		if not visible then
			saved = {}
			for _, d in ipairs(held:GetDescendants()) do
				if d:IsA("BasePart") then
					saved[#saved + 1] = { d, d.Transparency }
					d.Transparency = 1
				end
			end
			return saved
		end
		if saved then
			for i = 1, #saved do
				if saved[i][1].Parent then
					saved[i][1].Transparency = saved[i][2]
				end
			end
		end
		return nil
	end

	local function ignite(ps, item)
		local u = ps.unit
		local c = bladeColor(item)
		if ps.held then
			S.grow(ps.held, 0.15, 1, 0.6)
		end
		S.say(u.model, "vzz... VZZZMMM!", c, 1.2)
		S.fx("aura", { model = u.model, c = c, r = 4, time = 1.2 })
		local head = u.root.Position + UP * 1.6
		local look = S.dir(u, ps.aim)
		local side = Vector3.new(-look.Z, 0, look.X)
		S.cine(u, {
			title = "LAMA DI LUCE!",
			c = c,
			shots = {
				{ from = head + look * 3.2 + side * 0.8, at = head, t = 1.3, fov = 40 },
			},
		})
	end

	-- parata di luce: per 0,4 s il primo colpo preso torna indietro (una ogni 2,5 s)
	local function deflect(ps, item)
		local u = ps.unit
		local t = G.now()
		if u.parryReady and t < u.parryReady then
			return
		end
		u.parryUntil = t + 0.4
		u.parryReady = t + 2.5
		S.fx("shieldhit", { model = u.model, pos = u.root.Position + S.dir(u, ps.aim) * 2 })
	end

	local function throwDisc(ps, item, w)
		local u = ps.unit
		local k = S.mul(item)
		local c = bladeColor(item)
		local dir = S.dir(u, ps.aim)
		local from = u.root.Position + UP * 0.5
		local reach = math.clamp(28 * math.sqrt(item.size or 1), 20, 40)
		local far = from + dir * reach
		item.ready = G.now() + 1.9
		-- avviso: la fila che verra' tagliata
		S.fx("line", { from = from, to = far, c = c, w = 0.5 })
		S.warn(S.ground(from + dir * reach * 0.5), 3, 0.55, c)
		S.say(u.model, "VAI, LAMA!", c, 0.7)
		S.seq({
			{ 0.55, function()
				if not (u.alive and u.root) then
					return
				end
				local saved = showHeld(ps, false)
				local disc = S.part({ shape = "Cylinder", size = Vector3.new(0.25, 4.2, 4.2), color = c, neon = true, transp = 0.1, life = 2 })
				local core = S.part({ shape = "Cylinder", size = Vector3.new(0.3, 1.2, 1.2), color = Color3.new(1, 1, 1), neon = true, life = 2 })
				local hitOut, hitBack = {}, {}
				local start = u.root.Position + UP * 0.5
				S.say(start + UP * 2, "VRRRRUM!", c, 0.8)
				S.anim(1.2, function(a)
					if not (disc.Parent and u.alive and u.root) then
						return
					end
					local home = u.root.Position + UP * 0.5
					local p
					if a < 0.5 then
						p = start:Lerp(far, S.ease.out(a * 2))
					else
						p = far:Lerp(home, S.ease.inOut((a - 0.5) * 2))
					end
					local cf = CFrame.new(p) * CFrame.Angles(0, a * 45, 0) * CFrame.Angles(0, 0, math.pi / 2)
					disc.CFrame = cf
					core.CFrame = cf
					local set = a < 0.5 and hitOut or hitBack
					local n, list = S.hit(u, p, 3, 9 * k, { knock = 25, fx = item.fx, skip = set, bag = w })
					for i = 1, #list do
						if not set[list[i].u] then
							set[list[i].u] = true
							S.fx("beamhit", { pos = G.pos(list[i].u), c = c })
						end
					end
				end, function()
					S.remove(disc)
					S.remove(core)
					showHeld(ps, true, saved)
					if u.alive and u.model then
						S.say(u.model, "PRESA!", c, 0.7)
						S.fx("pulse", { pos = u.root.Position, r = 3, c = c })
					end
				end)
			end },
		})
		return true
	end

	return {
		route = "weapon",
		replaceUse = function(ps, item, w)
			local u = ps.unit
			if not (w and u and u.alive and u.root) then
				return false
			end
			if w.n == 1 then
				ignite(ps, item)
			end
			deflect(ps, item)
			if w.n % 4 == 0 then
				return throwDisc(ps, item, w)
			end
			return false
		end,
	}
end
