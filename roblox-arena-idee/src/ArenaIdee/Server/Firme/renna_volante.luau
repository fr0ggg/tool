-- RENNA VOLANTE (stella G, evocazione): la renna carica come sempre. Ogni tanto si impenna e pesta l'aria
-- "HOP HOP!": attorno al nemico compaiono una dopo l'altra, in cerchio, le sue impronte di zoccolo dorate
-- (come se galoppasse invisibile attorno a lui: e' l'avviso) e sopra la sua testa gira una corona di
-- campanelli. Al "DLIIIN!" la corona si stringe e cade giu': chi e' dentro viene sbalzato in alto.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local GOLD = Color3.fromRGB(255, 205, 70)
	local NP, NB = 8, 6

	local function prance(me, t, rec)
		local model = me.model
		if not (model and model.Parent and t and t.alive and S.alive(rec)) then
			return false
		end
		local item = rec.item
		local k = S.mul(item)
		local gold = item.colors[3] or GOLD
		local c = G.fxColor(item.fx, gold)
		local R = 4.5 * math.clamp(item.size or 1, 0.8, 1.5)
		local at = S.ground(G.pos(t))
		S.hold(me, 1.7)
		S.say(model, "HOP HOP!", gold, 0.9)
		S.pose(model, "LegFL", CFrame.Angles(-1, 0, 0), 0.2)
		S.pose(model, "LegFR", CFrame.Angles(-1, 0, 0), 0.2)
		S.warn(at, R, 1.1, c)
		-- impronte in cerchio, una alla volta
		local prints = {}
		for i = 1, NP do
			G.after((i - 1) * 0.08, function()
				if not S.alive(rec) then
					return
				end
				local ang = i / NP * math.pi * 2
				local p = at + Vector3.new(math.cos(ang) * R, 0.08, math.sin(ang) * R)
				prints[#prints + 1] = S.part({ shape = "Cylinder", size = Vector3.new(0.12, 1.1, 1.1), cf = CFrame.new(p) * CFrame.Angles(0, 0, math.pi / 2), color = c, neon = true, life = 1.8 })
			end, "renna")
		end
		-- corona di campanelli che gira sopra il nemico
		local bells = {}
		for i = 1, NB do
			bells[i] = S.part({ shape = "Ball", size = Vector3.new(0.8, 0.8, 0.8), color = gold, mat = "Metal", life = 1.8 })
		end
		local shrink = 0
		S.loop(function(dt, tt)
			if not bells[1].Parent then
				return false
			end
			local r = R * 0.8 * (1 - shrink)
			local h = 6 - 4.5 * shrink
			for i = 1, NB do
				local ang = i / NB * math.pi * 2 + tt * 3
				if bells[i].Parent then
					bells[i].CFrame = CFrame.new(at + Vector3.new(math.cos(ang) * r, h + math.sin(tt * 12 + i) * 0.2, math.sin(ang) * r))
				end
			end
			return tt < 1.6
		end, 1.7)
		G.after(1.0, function()
			S.pose(model, "LegFL", CFrame.new(), 0.2)
			S.pose(model, "LegFR", CFrame.new(), 0.2)
			S.anim(0.15, function(a)
				shrink = a
			end, function()
				if not (me.alive and S.alive(rec)) then
					return
				end
				S.show("label", at + UP * 5, { tx = "DLIIIN!", c = gold, size = 1.2 })
				S.show("ring", at, { c = gold, r = R })
				S.hit(me, at, R, 10 * k, { knock = 10, up = 40, stun = 0.5, fx = item.fx, bag = rec })
				for i = 1, #prints do
					if prints[i].Parent then
						S.show("sparkle", prints[i].Position, { c = gold, n = 3 })
						S.fade(prints[i], 0.4)
					end
				end
				for i = 1, NB do
					S.fade(bells[i], 0.3)
				end
			end)
		end, "renna")
		return true
	end

	return {
		onUnit = function(u, rec)
			u.special = {
				every = 7,
				range = 30,
				pause = 1.7,
				fn = function(me, t)
					return prance(me, t, rec)
				end,
			}
		end,
	}
end
