-- CAVALLO DI TROIA (stella G, evocazione): il cavallone di legno resta fermo e attira i colpi come sempre.
-- Ma ogni tanto si apre uno sportello sotto la pancia: "SORPRESA!". Saltano giu' quattro soldatini di
-- legno con la lancia, corrono in fila e circondano il nemico (cerchio a terra: l'avviso), poi tutti
-- insieme "ALL'ATTACCO!" lo pungono con le lance e tornano di corsa dentro il cavallo, che si richiude.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local WOOD = Color3.fromRGB(170, 120, 70)
	local DARK = Color3.fromRGB(110, 75, 45)
	local N = 4

	local function surprise(me, target, rec)
		local model = me.model
		if not (model and model.Parent and S.alive(rec) and target and target.alive) then
			return false
		end
		local item = rec.item
		local k = S.mul(item)
		local c = item.colors[1] or WOOD
		local fxc = G.fxColor(item.fx, Color3.fromRGB(255, 190, 80))
		local h = S.height(model)
		local belly = S.cf(model).Position + UP * (h * 0.35)
		local home = S.ground(belly)
		local at = S.ground(G.pos(target))
		-- lo sportello si crea una volta sola e resta attaccato al cavallo
		me.trojanHatch = me.trojanHatch or S.lid(model, { size = Vector3.new(2.4, 0.3, 3), pos = Vector3.new(0, h * 0.35, 0), hinge = Vector3.new(0, 0, 1.5), color = DARK, mat = "Wood" })
		local hatch = me.trojanHatch
		hatch:open(0.3, 100)
		S.say(model, "SORPRESA!", c, 0.9)
		local men = {}
		for i = 1, N do
			men[i] = {
				body = S.part({ size = Vector3.new(0.9, 1.4, 0.6), color = c, mat = "Wood", life = 3.2 }),
				head = S.part({ shape = "Ball", size = Vector3.new(0.8, 0.8, 0.8), color = Color3.fromRGB(220, 180, 120), mat = "Wood", life = 3.2 }),
				spear = S.part({ size = Vector3.new(0.15, 0.15, 3), color = DARK, mat = "Wood", life = 3.2 }),
				ang = (i - 1) * math.pi * 2 / N,
			}
		end
		S.loop(function(dt, t)
			if not (S.alive(rec) and model.Parent) or t > 3 then
				for i = 1, N do
					S.remove(men[i].body)
					S.remove(men[i].head)
					S.remove(men[i].spear)
				end
				if hatch.part.Parent then
					hatch:close(0.25)
				end
				return false
			end
			for i = 1, N do
				local m = men[i]
				local ring = at + Vector3.new(math.cos(m.ang), 0, math.sin(m.ang)) * 3.2
				local p, look, poke = nil, nil, 0
				local lag = (i - 1) * 0.08
				if t < 0.5 + lag then
					local a = math.clamp((t - 0.2 - lag) / 0.3, 0, 1)
					p = belly:Lerp(home, a)
					look = G.flatDir(home, at)
				elseif t < 1.2 then
					local a = math.clamp((t - 0.5 - lag) / (0.7 - lag), 0, 1)
					p = home:Lerp(ring, a) + UP * math.abs(math.sin(t * 18 + i)) * 0.4
					look = G.flatDir(home, ring)
				elseif t < 2.2 then
					p = ring
					look = G.flatDir(ring, at)
					if t > 1.75 and t < 2.0 then
						poke = 1.4
					end
				else
					local a = math.clamp((t - 2.2) / 0.6, 0, 1)
					p = ring:Lerp(belly, a) + UP * math.abs(math.sin(t * 18 + i)) * 0.4
					look = G.flatDir(ring, home)
				end
				if look.Magnitude < 0.01 then
					look = Vector3.new(0, 0, -1)
				end
				local cf = S.face(p + UP * 0.7, look)
				m.body.CFrame = cf
				m.head.CFrame = cf * CFrame.new(0, 1.1, 0)
				m.spear.CFrame = cf * CFrame.new(0.6, 0.3, -1 - poke) * CFrame.Angles(math.rad(-10), 0, 0)
			end
			return true
		end, 3.2)
		S.seq({
			{ 1.2, function()
				if S.alive(rec) then
					S.warn(at, 3.5, 0.6, fxc)
					S.say(at + UP * 6, "IN FORMAZIONE!", c, 0.6)
				end
			end },
			{ 1.8, function()
				if S.alive(rec) and model.Parent then
					S.show("label", at + UP * 5, { tx = "ALL'ATTACCO!", c = c, size = 1.1 })
					S.show("props", at + UP, { c = c, n = 6, mode = "wedge" })
					S.hit(me, at, 3.5, 8 * k, { knock = 20, up = 8, fx = item.fx, bag = rec })
				end
			end },
			{ 2.6, function()
				if model.Parent then
					S.say(model, "TUTTI DENTRO!", c, 0.6)
				end
			end },
		})
		return true
	end

	return {
		onUnit = function(u, rec)
			u.special = {
				every = 8,
				range = 40,
				pause = 1,
				fn = function(me, target)
					return surprise(me, target, rec)
				end,
			}
		end,
	}
end
