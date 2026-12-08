-- BALESTRA (stella C, arma): al primo colpo e poi uno si' e uno no, il "DARDO A CORDA". Giri la
-- manovella ("CRIC CRIC", la corsia tratteggiata si accende: l'avviso), poi il dardo parte trascinandosi
-- dietro una corda. Se pianta qualcuno la corda si tende e la manovella gira all'indietro: il nemico
-- viene tirato fino ai tuoi piedi ("VIENI QUI!"). Appena arriva, un cerchietto davanti a te e un
-- calcio lo rispedisce lontano: "E VAI!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local ROPE = Color3.fromRGB(200, 170, 110)
	local IRON = Color3.fromRGB(150, 150, 160)

	local function muzzleOf(u)
		local m = G.muzzle and G.muzzle(u)
		local chest = u.root.Position + UP * 1.5
		if typeof(m) ~= "Vector3" or (m - chest).Magnitude > 8 then
			return chest + u.root.CFrame.LookVector * 1.5
		end
		return m
	end

	local function stretch(part, a, b, w)
		local len = math.max(0.1, (b - a).Magnitude)
		part.Size = Vector3.new(w, w, len)
		part.CFrame = CFrame.lookAt((a + b) / 2, b)
	end

	local function reelIn(u, t, item, w, rope, bolt)
		local k = S.mul(item)
		S.say(u.model, "VIENI QUI!", ROPE, 0.8)
		S.status(t, "stun", 1.1, 1, u)
		S.anim(0.8, function()
			if not (u.alive and t.alive) then
				return
			end
			local me = G.pos(u)
			local tp = G.pos(t)
			local d = tp - me
			local flat = Vector3.new(d.X, 0, d.Z)
			if flat.Magnitude > 3 then
				G.pull(t, -flat.Unit * math.min(flat.Magnitude - 3, 1.2))
			end
			stretch(rope, muzzleOf(u), tp + UP, 0.15)
			bolt.CFrame = CFrame.new(tp + UP)
		end, function()
			S.remove(rope)
			S.remove(bolt)
			if not (u.alive and t.alive) then
				return
			end
			local dir = G.flatDir(G.pos(u), G.pos(t))
			local spot = S.ground(G.pos(u) + dir * 3)
			S.warn(spot, 3, 0.5, IRON)
			S.seq({
				{ 0.5, function()
					if u.alive then
						local n = S.hit(u, spot + UP * 1.5, 3.5, 7 * k, { knock = 85, fx = item.fx, bag = w })
						if n > 0 then
							S.show("label", spot + UP * 3, { tx = "E VAI!", c = ROPE })
						end
					end
				end },
			})
		end)
	end

	local function ropeBolt(ps, item, w)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return false
		end
		local k = S.mul(item)
		local dir = S.dir(u, ps.aim)
		local range = 42
		S.say(u.model, "CRIC CRIC", IRON, 0.5)
		for i = 1, 5 do
			S.warn(S.ground(G.pos(u) + dir * (i * 7)), 1.5, 0.5, ROPE)
		end
		S.seq({
			{ 0.5, function()
				if not (u.alive and u.root) then
					return
				end
				local from = muzzleOf(u)
				dir = S.dir(u, ps.aim)
				local bolt = S.part({ size = Vector3.new(0.25, 0.25, 1.8), color = IRON, mat = "Metal", life = 2.5 })
				local rope = S.part({ size = Vector3.new(0.12, 0.12, 0.2), color = ROPE, mat = "Fabric", life = 2.5 })
				local prev = from
				local caught = nil
				S.fx("muzzle", { pos = from, c = ROPE })
				local h
				h = S.anim(0.35, function(a)
					if caught or not u.alive then
						return
					end
					local p = from + dir * range * a
					bolt.CFrame = CFrame.lookAt(p, p + dir)
					stretch(rope, muzzleOf(u), p, 0.12)
					local got = S.sweep(u, prev, p, 1.2, 9 * k, { knock = 0, fx = item.fx, bag = w }, {})
					prev = p
					if got[1] then
						caught = got[1]
						h:stop()
						S.fx("hit", { pos = G.pos(caught), c = ROPE })
						reelIn(u, caught, item, w, rope, bolt)
					end
				end, function()
					if not caught then
						S.fade(rope, 0.3)
						S.fade(bolt, 0.3)
					end
				end)
			end },
		})
		return true
	end

	return {
		route = "weapon",
		replaceUse = function(ps, item, w)
			if not w or (w.n or 1) % 2 ~= 1 then
				return false
			end
			return ropeBolt(ps, item, w)
		end,
	}
end
