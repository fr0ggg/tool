-- ARCO (stella B, arma): i tiri normali restano. Ogni terzo tiro tendi l'arco: la freccia si carica di
-- luce (barra "CARICA"), la scocchi dritta in cielo, lassu' scoppia in una stella e si divide in una
-- pioggia di frecce dorate che cade sul cerchio segnato attorno al punto mirato. La freccia piu' grossa
-- cade proprio al centro. Le frecce restano piantate per terra un attimo, poi svaniscono.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local LIGHT = Color3.fromRGB(255, 236, 140)
	local WOOD = Color3.fromRGB(150, 100, 55)

	-- freccia che punta in giu' (asse lungo Z ruotato verso il basso)
	local function downCf(p, tilt)
		return CFrame.new(p) * CFrame.Angles(math.pi / 2 + (tilt or 0), 0, 0)
	end

	local function rain(ps, item, w)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return false
		end
		local k = S.mul(item)
		local c = G.fxColor(item.fx, LIGHT)
		local sz = math.clamp(item.size or 1, 0.7, 2)
		local center = S.ground(S.aim(u, ps.aim, 45))
		local r = 7 * sz
		local n = math.clamp(6 + (item.count or 1), 7, 12)
		item.ready = math.max(item.ready or 0, G.now() + 2.4)

		-- 1) tende l'arco: la luce si carica
		S.say(u.model, "TENDO...", c, 0.7)
		S.show("meter", u.model, { tx = "CARICA", c = c, dur = 0.6 })
		S.fx("aura", { model = u.model, c = c, r = 3, time = 0.6 })
		-- il cerchio a terra si vede da subito (la pioggia arriva dopo ~1,5 s)
		S.warn(center, r, 1.5, c)

		S.seq({
			{ 0.6, function()
				if not (u.alive and u.root) then
					return
				end
				-- 2) la freccia di luce sale in cielo
				local from = u.root.Position + UP * 2
				local sky = from + UP * 34
				local arrow = S.part({ size = Vector3.new(0.35, 0.35, 3.2), color = c, neon = true, cf = downCf(from, math.pi), life = 1 })
				S.anim(0.35, function(a)
					if arrow.Parent then
						arrow.CFrame = downCf(from:Lerp(sky, S.ease.out(a)), math.pi)
					end
				end, function()
					S.remove(arrow)
					S.flash(sky, c, 5)
					S.show("sparkle", sky, { c = c, n = 14, r = 4 })
				end)
				S.say(u.model, "IN ALTO!", c, 0.7)
			end },
			{ 0.95, function()
				S.show("ring", center, { c = c, r = r, dur = 1 })
			end },
		})

		-- 3) la pioggia: la prima al centro, le altre sparse nel cerchio
		local opts = { bag = w, fx = item.fx, knock = 12 }
		for i = 1, n do
			S.seq({
				{ 1.25 + i * 0.07, function()
					local p
					local big = i == 1
					if big then
						p = center
					else
						local a = math.random() * math.pi * 2
						local d = math.sqrt(math.random()) * r
						p = S.ground(center + Vector3.new(math.cos(a) * d, 0, math.sin(a) * d))
					end
					local len = big and 4.5 or 2.6
					local tilt = (math.random() - 0.5) * 0.4
					local ar = S.part({ size = Vector3.new(big and 0.5 or 0.25, big and 0.5 or 0.25, len), color = big and c or WOOD, neon = big, cf = downCf(p + UP * 30, tilt), life = 2.4 })
					S.anim(0.25, function(a)
						if ar.Parent then
							ar.CFrame = downCf((p + UP * 30):Lerp(p + UP * (len * 0.35), a), tilt)
						end
					end, function()
						S.fx("poof", { pos = p, r = big and 2.5 or 1.2, c = c })
						if big then
							S.hit(u, p, 3, 9 * k, opts)
							S.show("label", p, { tx = "TUNK!", c = c })
						else
							S.hit(u, p, 2.2, 4 * k, opts)
						end
						G.after(1.2, function()
							if ar.Parent then
								S.fade(ar, 0.5)
							end
						end, "freccia")
					end)
				end },
			})
		end
		return true
	end

	return {
		route = "weapon",
		replaceUse = function(ps, item, w)
			if not w or (w.n or 0) % 3 ~= 2 then
				return false
			end
			return rain(ps, item, w)
		end,
	}
end
