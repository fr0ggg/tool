-- RAZZO SPAZIALE (stella C): il razzo si pianta dritto e la barra "SPINTA" si riempie mentre dalla
-- base escono sbuffi; attorno si accende un anello d'avviso. Al decollo una ciambella di fumo enorme
-- rotola via lungo il prato: spinge lontano e acceca (chi e' dentro va a zig-zag, confuso). In alto
-- "STADIO 1 SGANCIATO!": il primo stadio si stacca, cade girando sul nemico (ombra/cerchio a terra) e
-- si schianta in fiamme. Poi il razzo ridiscende piano sui retrorazzi.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local SMOKE = Color3.fromRGB(215, 215, 220)
	local FIRE = Color3.fromRGB(255, 130, 40)

	local function launch(me, t, rec)
		local model = me.model
		if not (model and model.Parent and t and t.alive and S.alive(rec)) then
			return false
		end
		local item = rec.item
		local k = S.mul(item)
		local c = G.fxColor(item.fx, FIRE)
		local h = math.clamp(me.height or 6, 3, 14)
		S.hold(me, 4.2)
		local g = S.ground(me.pos)
		local r = 12
		local h0 = me.hover or 0

		-- 1) carica della spinta
		S.show("meter", model, { tx = "SPINTA", c = c, dur = 0.9 })
		S.warn(g, r, 0.9, SMOKE)
		for i = 0, 2 do
			G.after(i * 0.3, function()
				if me.alive then
					S.fx("poof", { pos = S.ground(me.pos), r = 2 + i, c = SMOKE })
				end
			end, "sbuffi")
		end

		S.seq({
			-- 2) decollo e ciambella di fumo
			{ 0.9, function()
				if not (me.alive and S.alive(rec)) then
					return
				end
				S.say(model, "DECOLLO!", c, 0.8)
				S.anim(1.0, function(a)
					if me.alive then
						me.hover = h0 + 18 * S.ease.inOut(a)
					end
				end)
				local donut = {}
				for i = 1, 8 do
					donut[i] = S.part({ size = Vector3.new(2.5, 2.5, 2.5), shape = "Ball", color = SMOKE, transp = 0.25, life = 1.2 })
				end
				S.anim(0.9, function(a)
					local rr = 2 + (r - 2) * S.ease.out(a)
					for i = 1, 8 do
						local ang = i / 8 * math.pi * 2
						if donut[i].Parent then
							donut[i].CFrame = CFrame.new(g + Vector3.new(math.cos(ang) * rr, 1.2, math.sin(ang) * rr))
							donut[i].Size = Vector3.new(2.5, 2.5, 2.5) * (1 + a)
							donut[i].Transparency = 0.25 + 0.6 * a
						end
					end
				end)
				S.fx("cloud", { pos = g, r = r, c = SMOKE, time = 1.2 })
				local n, list = S.hit(me, g, r, 4 * k, { knock = 70, fx = item.fx, bag = rec })
				for i = 1, #list do
					S.status(list[i].u, "confuse", 1.5, 1, me)
				end
			end },
			-- 3) sgancio del primo stadio sul nemico
			{ 1.9, function()
				if not (me.alive and S.alive(rec)) then
					return
				end
				local land = S.ground(t.alive and G.pos(t) or me.pos)
				S.say(model, "STADIO 1 SGANCIATO!", Color3.new(1, 1, 1), 1)
				S.warn(land, 5, 1.0, c)
				local stage = S.part({ size = Vector3.new(h * 0.4, h * 0.35, h * 0.4), shape = "Cylinder", color = item.colors[1] or Color3.new(1, 1, 1), mat = "Metal", life = 1.5 })
				local from = me.pos + UP * (h0 + 18)
				S.anim(1.0, function(a)
					if stage.Parent then
						local p = from:Lerp(land + UP * 1, a * a) + Vector3.new(math.sin(a * 6), 0, math.cos(a * 6)) * (1 - a) * 2
						stage.CFrame = CFrame.new(p) * CFrame.Angles(a * 8, 0, math.pi / 2 + a * 5)
					end
				end, function()
					S.remove(stage)
					if me.alive then
						S.boom(me, land, 5, 10 * k, { knock = 50, fx = item.fx, c = c, bag = rec })
						S.show("props", land + UP, { c = item.colors[1] or Color3.new(1, 1, 1), n = 6, mode = "cyl" })
					end
				end)
			end },
			-- 4) ridiscesa sui retrorazzi
			{ 3.1, function()
				if not me.alive then
					return
				end
				S.fx("jet", { model = model, time = 1 })
				S.anim(1.0, function(a)
					if me.alive then
						me.hover = h0 + 18 * (1 - S.ease.inOut(a))
					end
				end)
			end },
		})
		return true
	end

	return {
		onUnit = function(u, rec)
			u.special = {
				every = 8,
				range = 22,
				pause = 4,
				fn = function(me, t)
					return launch(me, t, rec)
				end,
			}
		end,
	}
end
