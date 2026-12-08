-- BOOMERANG (stella B, arma da lancio): i lanci normali restano. Ogni terzo lancio il percorso di un
-- grande 8 si disegna per terra davanti a te; poi il boomerang parte fischiando, gira il primo anello,
-- passa dall'incrocio, gira l'anello lontano e torna, colpendo chi sta sul percorso (una volta per anello).
-- Al ritorno lo prendi al volo con uno sbuffo di vento.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local WIND = Color3.fromRGB(220, 245, 255)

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

	-- punto dell'8 (lemniscata in piedi davanti a te): t da 0 a 2*pi, incrocio a meta' strada
	local function eight(o, dir, side, D, W, t)
		local f = D * (1 - math.cos(t)) / 2
		local s = W * math.sin(t) * math.cos(t)
		return o + dir * f + side * s
	end

	local function figure(ps, item, w)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return false
		end
		local k = S.mul(item)
		local sz = math.clamp(item.size or 1, 0.7, 2)
		local c = G.fxColor(item.fx, item.colors[2] or Color3.fromRGB(230, 60, 50))
		local dir = S.dir(u, ps.aim)
		local side = Vector3.new(-dir.Z, 0, dir.X)
		local D = math.clamp(32 * (item.speedMul or 1), 24, 44)
		local W = 22
		local o = G.pos(u) + UP * 0.5
		local opts = { bag = w, fx = item.fx, knock = 30 }
		item.ready = math.max(item.ready or 0, G.now() + 2.8)

		-- 1) il percorso si disegna per terra
		S.say(u.model, "GUARDA L'OTTO!", c, 0.8)
		local N = 16
		for i = 0, N - 1 do
			local a = eight(o, dir, side, D, W, i / N * math.pi * 2)
			local b = eight(o, dir, side, D, W, (i + 1) / N * math.pi * 2)
			S.fx("line", { from = S.ground(a) + UP * 0.2, to = S.ground(b) + UP * 0.2, c = c, w = 0.3 })
		end
		S.warn(S.ground(eight(o, dir, side, D, W, math.pi * 0.25)), 3, 0.6, c)
		S.warn(S.ground(eight(o, dir, side, D, W, math.pi * 0.75)), 3, 0.6, c)

		local saved = hideHeld(ps)
		S.seq({
			{ 0.6, function()
				if not (u.alive and u.root) then
					showHeld(saved)
					return
				end
				-- 2) il volo: due anelli, un colpo per anello
				local bm = S.prop("boomerang", "", { item.colors[1], item.colors[2] or item.colors[1], item.colors[3] or item.colors[1] }, 2.2 * sz)
				local seenA, seenB = {}, {}
				local prev = o
				local whistle = 0
				S.say(o + dir * 4 + UP * 2, "FIIIUUU!", WIND, 0.8)
				S.anim(1.9, function(a, dt)
					if not (bm.Parent and u.alive and u.root) then
						return
					end
					local t = a * math.pi * 2
					local p = eight(o, dir, side, D, W, t) + UP * 1.5
					-- nell'ultimo tratto va a cercare la tua mano
					if a > 0.85 then
						p = p:Lerp(u.root.Position + UP * 0.6, (a - 0.85) / 0.15)
					end
					S.place(bm, CFrame.new(p) * CFrame.Angles(0, a * 60, 0))
					local seen = (a < 0.5) and seenA or seenB
					local hits = S.sweep(u, prev, p, 2.2 * sz, 8 * k, opts, seen)
					for i = 1, #hits do
						S.fx("hit", { pos = G.pos(hits[i]), c = c })
						S.show("label", G.pos(hits[i]), { tx = "TOC!", c = c })
					end
					whistle = whistle + dt
					if whistle > 0.3 then
						whistle = 0
						S.fx("pop", { pos = p, r = 1, c = WIND })
					end
					prev = p
				end, function()
					S.remove(bm)
					showHeld(saved)
					-- 3) presa al volo con lo sbuffo di vento
					if u.alive and u.model then
						S.show("smoke", u.model, { c = WIND, n = 6 })
						S.fx("pulse", { pos = u.root.Position, r = 3, c = WIND })
						S.say(u.model, "FUFF! PRESO!", WIND, 0.8)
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
			return figure(ps, item, w)
		end,
	}
end
