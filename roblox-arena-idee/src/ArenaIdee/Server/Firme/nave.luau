-- NAVE (stella C): "ANCORA!": dal ponte si alza l'ancora appesa alla catena, gira in aria sopra la nave
-- e cala come un martello sul cerchio segnato (TUNG!). Poi la catena si riavvolge e l'ancora torna a
-- bordo trascinando verso la nave chi le sta vicino. Infine il fumaiolo sbuffa e la sirena di bordo fa
-- "TUUUUU!": davanti alla prua si accende il ventaglio e l'onda sonora spinge via tutti.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local IRON = Color3.fromRGB(70, 75, 85)
	local SEA = Color3.fromRGB(80, 170, 255)

	local function anchorAndHorn(me, t, rec)
		local model = me.model
		if not (model and model.Parent and t and t.alive and S.alive(rec)) then
			return false
		end
		local item = rec.item
		local k = S.mul(item)
		local c = G.fxColor(item.fx, SEA)
		local h = math.clamp(me.height or 6, 3, 14)
		S.hold(me, 3.8)
		local dir = G.flatDir(me.pos, G.pos(t))
		me.facing = dir
		local deck = function()
			return me.pos + UP * h * 0.9
		end

		-- 1) l'ancora sale e gira sopra la nave
		local anchor = S.prop("hook", "anchor", { IRON }, 2.4)
		local chain = S.part({ size = Vector3.new(0.25, 0.25, 1), color = IRON, mat = "Metal", life = 3.4 })
		local apos = deck()
		local function drawChain()
			if chain.Parent and anchor.Parent and me.alive then
				local a, b = deck(), apos
				chain.Size = Vector3.new(0.25, 0.25, math.max(0.3, (b - a).Magnitude))
				chain.CFrame = CFrame.lookAt((a + b) / 2, b)
				S.place(anchor, CFrame.new(apos) * CFrame.Angles(math.pi, 0, 0))
			end
		end
		S.say(model, "ANCORA!", Color3.new(1, 1, 1), 0.8)
		local land = S.ground(G.pos(t))
		S.warn(land, 4, 0.9, c)
		S.anim(0.6, function(a)
			local ang = a * math.pi * 3
			apos = deck() + UP * (2 + a * 6) + Vector3.new(math.cos(ang), 0, math.sin(ang)) * 3
			drawChain()
		end)

		S.seq({
			-- cala come un martello
			{ 0.6, function()
				local from = apos
				S.anim(0.3, function(a)
					apos = from:Lerp(land + UP * 1.2, a * a)
					drawChain()
				end, function()
					if not (me.alive and S.alive(rec)) then
						return
					end
					S.fx("crater", { pos = land, r = 3.5 })
					S.shake(land, 1.5)
					S.show("label", land + UP * 4, { tx = "TUNG!", c = IRON })
					S.hit(me, land, 4, 10 * k, { knock = 10, stun = 0.5, fx = item.fx, bag = rec })
				end)
			end },
			-- 2) la catena si riavvolge: chi e' vicino viene trascinato
			{ 1.3, function()
				local from = apos
				local caught = G.targets(me.team, land, 5)
				S.anim(0.7, function(a, dt)
					if not me.alive then
						return
					end
					apos = from:Lerp(deck(), S.ease.inOut(a))
					drawChain()
					for i = 1, #caught do
						local o = caught[i].u
						if o.alive and (G.pos(o) - me.pos).Magnitude > h then
							G.pull(o, G.flatDir(G.pos(o), me.pos) * 14 * dt)
						end
					end
				end, function()
					S.remove(anchor)
					S.remove(chain)
				end)
			end },
			-- 3) la sirena di bordo
			{ 2.1, function()
				if not (me.alive and S.alive(rec)) then
					return
				end
				S.show("smoke", me.pos + UP * h, { c = Color3.fromRGB(60, 60, 60), n = 5 })
				S.warn(S.ground(me.pos + dir * 9), 7, 0.7, c)
			end },
			{ 2.8, function()
				if not (me.alive and S.alive(rec)) then
					return
				end
				S.say(model, "TUUUUUU!", Color3.new(1, 1, 1), 1.2)
				local from = me.pos + UP * 2
				S.fx("cone", { from = from, dir = dir, range = 18, c = c })
				S.show("ring", S.ground(me.pos + dir * 4), { c = c, r = 10, n = 3 })
				S.cone(me, from, dir, 18, 70, 5 * k, { knock = 80, fx = item.fx, bag = rec })
			end },
		})
		return true
	end

	return {
		onUnit = function(u, rec)
			u.special = {
				every = 8,
				range = 26,
				pause = 3.6,
				fn = function(me, t)
					return anchorAndHorn(me, t, rec)
				end,
			}
		end,
	}
end
