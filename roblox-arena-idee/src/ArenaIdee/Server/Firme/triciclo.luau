-- TRICICLO (stella H, cavalcatura): arranca e investe come sempre. Ogni tanto si pianta e pedala a vuoto
-- con tutte le forze ("NNNNGH!"), la barra della carica si riempie e dalle ruote esce fumo... finche' la
-- ruota davanti si stacca: "OPS! LA RUOTA!". La ruota scappa a balzi verso il nemico (un cerchio per ogni
-- rimbalzo) e l'ultimo balzo gli finisce in testa, "BOING!": resta confuso e incredulo. Poi "RUOTA DI SCORTA!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local RUBBER = Color3.fromRGB(35, 35, 40)

	local function wheel(me, t, rec)
		local model = me.model
		if not (model and model.Parent and t and t.alive and S.alive(rec)) then
			return false
		end
		local item = rec.item
		local k = S.mul(item)
		local band = item.colors[1] or Color3.fromRGB(230, 40, 40)
		local c = G.fxColor(item.fx, Color3.fromRGB(170, 120, 255))
		S.hold(me, 2.8)
		S.say(model, "NNNNGH!", band, 0.9)
		S.show("meter", model, { tx = "PEDALA!", c = band, dur = 0.8 })
		S.show("smoke", me.pos, { c = Color3.fromRGB(200, 200, 200), n = 5 })
		local P = S.ground(G.pos(t))
		local start, B1, B2
		local tire = S.part({ shape = "Cylinder", size = Vector3.new(0.6, 2.4, 2.4), color = RUBBER, life = 3 })
		local hub = S.part({ shape = "Cylinder", size = Vector3.new(0.7, 1, 1), color = band, life = 3 })
		local free = false
		S.loop(function(dt, tt)
			if not (tire.Parent and model.Parent) then
				return false
			end
			if not free then
				local base = S.cf(model) * CFrame.new(0, 1.2, -S.height(model) * 0.45)
				tire.CFrame = base * CFrame.Angles(-tt * 30, 0, 0)
			end
			hub.CFrame = tire.CFrame
			return tt < 2.9
		end, 3)
		local function hop(from, to, time, arc, R, dmg, last)
			S.fly(tire, from, to, time, arc, function()
				if not (me.alive and S.alive(rec)) then
					return
				end
				S.fx("jump", { pos = to, c = band })
				if last then
					S.show("label", to + UP * 6, { tx = "BOING!", c = band, size = 1.1 })
					local _, list = S.hit(me, to, R, dmg, { knock = 10, up = 10, fx = item.fx, bag = rec })
					for j = 1, #(list or {}) do
						S.status(list[j].u, "confuse", 1.5, 1, me)
						S.show("glyphs", list[j].u, { tx = "?!", c = c, mode = "spin", dur = 1 })
						S.show("bubble", list[j].u, { tx = "UN TRICICLO?! DAVVERO?!", c = c })
					end
					S.fly(tire, to, S.ground(to + G.flatDir(start, to) * 8) + UP * 1.2, 0.5, 2, function()
						S.fade(tire, 0.3)
						S.fade(hub, 0.3)
					end, 3)
				else
					S.show("label", to + UP * 3, { tx = "BOING", c = band, size = 0.5 })
					S.hit(me, to, R, dmg, { knock = 5, fx = item.fx, bag = rec })
				end
			end, 2)
		end
		S.seq({
			{ 0.3, function()
				if t.alive then
					P = S.ground(G.pos(t))
				end
				start = S.ground(me.pos)
				B1 = start:Lerp(P, 0.4)
				B2 = start:Lerp(P, 0.72)
				S.warn(B1, 2.5, 1.0, band)
				S.warn(B2, 2.5, 1.3, band)
				S.warn(P, 3.5, 1.65, c)
			end },
			{ 1.0, function()
				if not (me.alive and S.alive(rec) and tire.Parent) then
					return
				end
				free = true
				S.say(model, "OPS! LA RUOTA!", band, 0.8)
				local from = tire.Position
				hop(from, B1 + UP * 1.2, 0.3, 3, 2.5, 2 * k, false)
				G.after(0.32, function()
					hop(B1 + UP * 1.2, B2 + UP * 1.2, 0.3, 4, 2.5, 2 * k, false)
				end, "triciclo")
				G.after(0.64, function()
					hop(B2 + UP * 1.2, P + UP * 1.2, 0.32, 6, 3.5, 6 * k, true)
				end, "triciclo")
			end },
			{ 1.3, function()
				if model.Parent then
					S.say(model, "UFFA!", band, 0.6)
				end
			end },
			{ 2.3, function()
				if me.alive and model.Parent then
					S.say(model, "RUOTA DI SCORTA!", band, 0.7)
					S.show("sparkle", model, { c = band, n = 6 })
				end
			end },
		})
		return true
	end

	return {
		onUnit = function(u, rec)
			u.special = {
				every = 6,
				range = 28,
				pause = 2.8,
				next = G.now() + 0.4,
				fn = function(me, t)
					return wheel(me, t, rec)
				end,
			}
		end,
	}
end
