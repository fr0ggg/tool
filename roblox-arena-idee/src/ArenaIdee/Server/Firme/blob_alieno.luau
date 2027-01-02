-- BLOB ALIENO (stella G, evocazione): i tre blob balzano e si appiccicano come sempre. A turno uno fa
-- "BLURP!", si spalma per terra e una pozza verde fluorescente scivola via come un'ombra fino ai piedi
-- del nemico. La' la pozza si allarga e si riempie di simboli alieni (l'avviso)... poi "SPLORT!": ne
-- schizza fuori una colonna di gelatina che lo spara in aria e lo lascia tutto appiccicoso.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local GOO = Color3.fromRGB(110, 255, 90)

	local function geyser(me, target, rec)
		local model = me.model
		if not (model and model.Parent and S.alive(rec) and target and target.alive) then
			return false
		end
		local item = rec.item
		local k = S.mul(item)
		local c = item.colors[1] or GOO
		local fxc = G.fxColor(item.fx, c)
		S.hold(me, 1.8)
		local from = S.ground(me.pos)
		local at = S.ground(G.pos(target))
		S.say(model, "BLURP!", c, 0.7)
		S.show("tint", model, { c = c, dur = 0.6 })
		local pool = S.part({ shape = "Cylinder", size = Vector3.new(0.2, 2, 2), color = c, neon = true, transp = 0.3, life = 2.6 })
		local col = S.part({ shape = "Cylinder", size = Vector3.new(1, 3, 3), color = c, mat = "Glass", transp = 0.35, life = 2.6 })
		col.Transparency = 1
		local flat = CFrame.Angles(0, 0, math.pi / 2)
		-- la pozza scivola fino al nemico
		S.anim(0.5, function(a)
			if pool.Parent then
				local p = from:Lerp(at, S.ease.inOut(a)) + UP * 0.12
				pool.CFrame = CFrame.new(p) * flat
				pool.Size = Vector3.new(0.2, 2 + math.sin(a * math.pi) * 1.5, 2)
			end
		end)
		S.seq({
			{ 0.5, function()
				if not (pool.Parent and S.alive(rec)) then
					return
				end
				S.warn(at, 3.5, 0.7, fxc)
				S.show("glyphs", at + UP * 0.5, { tx = "@#%&", c = c, n = 8, mode = "swirl", dur = 0.7 })
				S.anim(0.6, function(a)
					if pool.Parent then
						pool.Size = Vector3.new(0.2, 2 + a * 5, 2 + a * 5)
					end
				end)
			end },
			{ 1.2, function()
				if not (S.alive(rec) and model.Parent) then
					return
				end
				S.show("label", at + UP * 6, { tx = "SPLORT!", c = c, size = 1.2 })
				S.fx("geyser", { c = c, pos = at, r = 3 })
				col.Transparency = 0.35
				S.anim(0.5, function(a)
					if col.Parent then
						local h = 12 * math.sin(math.min(1, a * 1.6) * math.pi / 2) * (1 - a * a * 0.6)
						col.Size = Vector3.new(math.max(0.2, h), 3, 3)
						col.CFrame = CFrame.new(at + UP * (h / 2)) * flat
					end
				end)
				local _, list = S.hit(me, at, 3.5, 6 * k, { knock = 5, up = 35, fx = item.fx, bag = rec })
				for i = 1, #(list or {}) do
					S.status(list[i].u, "sticky", 2, 1, me)
				end
			end },
			{ 1.8, function()
				if pool.Parent then
					S.fade(pool, 0.6)
				end
				if col.Parent then
					S.fade(col, 0.4)
				end
				if model.Parent then
					S.say(model, "GLOP GLOP", c, 0.6)
				end
			end },
		})
		return true
	end

	return {
		onUnit = function(u, rec)
			-- i tre blob partono sfalsati, non tutti insieme
			rec.blobN = (rec.blobN or 0) + 1
			u.special = {
				next = G.now() + 0.3 + (rec.blobN - 1) * 1.3,
				every = 6 + math.random() * 2,
				range = 30,
				pause = 1.8,
				fn = function(me, target)
					return geyser(me, target, rec)
				end,
			}
		end,
	}
end
