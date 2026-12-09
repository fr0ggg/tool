-- FORZIERE (stella C, creatura): il forziere mostro insegue e morde come sempre. Ogni tanto si ferma,
-- gli occhi brillano e dice "GNAM..."; una riga rosa a terra avvisa: poi la LINGUA lunga schizza fuori
-- dalla bocca dentata, si attacca al nemico e lo tira dentro il forziere. CRUNCH! Il forziere salta e
-- mastica (sobbalzi), poi lo risputa lontano ("PTUI!") insieme a una manciata di monete d'oro.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local PINK = Color3.fromRGB(240, 110, 150)
	local GOLD = Color3.fromRGB(255, 205, 60)

	local function tongue(me, t, rec)
		local model = me.model
		if not (model and model.Parent and t and t.alive and S.alive(rec)) then
			return false
		end
		local item = rec.item
		local k = S.mul(item)
		local gold = item.colors[2] or GOLD
		local c = G.fxColor(item.fx, PINK)
		local h = me.height or 3
		S.hold(me, 2.6)
		me.facing = G.flatDir(me.pos, G.pos(t))
		-- 1) avviso: occhi che brillano, riga rosa verso il nemico
		local mouth = me.pos + UP * h * 0.45 + me.facing * (me.radius or 1.5)
		local aimAt = G.pos(t)
		S.say(model, "GNAM...", gold, 0.7)
		S.show("tint", model, { c = gold, dur = 0.6 })
		S.fx("line", { from = S.ground(mouth) + UP * 0.15, to = S.ground(aimAt) + UP * 0.15, c = c, w = 1.2 })
		S.warn(S.ground(aimAt), 2.5, 0.6, c)
		local tip = S.part({ shape = "Ball", size = Vector3.new(1.2, 1.2, 1.2), color = c, life = 2.4 })
		local band = S.part({ size = Vector3.new(0.6, 0.25, 1), color = c, life = 2.4 })
		tip.CFrame = CFrame.new(mouth)
		band.Transparency = 1
		local caught = nil
		local seen = {}
		local function draw(p)
			local m = me.pos + UP * h * 0.45 + me.facing * (me.radius or 1.5)
			tip.CFrame = CFrame.new(p)
			local len = (p - m).Magnitude
			if len > 0.1 then
				band.Size = Vector3.new(0.6, 0.25, len)
				band.CFrame = CFrame.lookAt((p + m) / 2, p)
			end
		end
		S.seq({
			-- 2) la lingua schizza fuori
			{ 0.6, function()
				if not (me.alive and S.alive(rec)) then
					return
				end
				band.Transparency = 0
				S.warn(S.ground(me.pos + me.facing * 1.5), 3.5, 0.65, Color3.fromRGB(255, 70, 50))
				local prev = mouth
				S.anim(0.22, function(a)
					if caught or not tip.Parent then
						return
					end
					local p = mouth:Lerp(aimAt + UP * 1.5, a)
					draw(p)
					local got = S.sweep(me, prev, p, 1.2, 4 * k, { knock = 0, bag = rec }, seen)
					prev = p
					if got[1] then
						caught = got[1]
						S.say(G.pos(caught) + UP * 3, "SLURP!", c, 0.8)
					end
				end, function()
					-- 3) ritira la lingua (con il nemico attaccato, se l'ha preso)
					local back = tip.Parent and tip.Position or mouth
					S.anim(0.4, function(a)
						if not tip.Parent then
							return
						end
						local m = me.pos + UP * h * 0.45 + me.facing * (me.radius or 1.5)
						local p = back:Lerp(m, a)
						draw(p)
						if caught and caught.alive then
							local d = p - G.pos(caught)
							G.pull(caught, Vector3.new(d.X, 0, d.Z) * 0.5)
						end
					end, function()
						S.remove(tip)
						S.remove(band)
					end)
				end)
			end },
			-- 4) CRUNCH: masticata con i sobbalzi
			{ 1.25, function()
				if not (me.alive and S.alive(rec)) then
					return
				end
				S.show("label", model, { tx = "CRUNCH!", c = gold })
				S.fx("bite", { model = model, pos = me.pos + me.facing * 2 })
				S.hit(me, me.pos + me.facing * 1.5, 3.5, 9 * k, { knock = 0, stun = 0.8, fx = item.fx, bag = rec })
				S.anim(0.7, function(a)
					if me.alive then
						me.hover = math.abs(math.sin(a * math.pi * 4)) * 1.2
					end
				end, function()
					if me.alive then
						me.hover = 0
					end
				end)
			end },
			-- 5) PTUI! lo risputa con le monete
			{ 2.0, function()
				if not me.alive then
					return
				end
				local mp = me.pos + UP * h * 0.5
				S.say(model, "PTUI!", gold, 0.8)
				S.fx("coins", { pos = mp })
				S.show("props", mp, { c = gold, n = 8, mode = "cyl" })
				if caught and caught.alive then
					G.knock(caught, me.facing * 70 + UP * 35)
					S.hitOne(me, caught, 3 * k, { knock = 0, bag = rec })
				end
				S.release(me)
			end },
		})
		return true
	end

	return {
		onUnit = function(u, rec)
			u.special = {
				every = 6,
				range = 18,
				pause = 2.6,
				fn = function(me, t)
					return tongue(me, t, rec)
				end,
			}
		end,
	}
end
