-- AUTO DA CORSA (stella C): accanto alla monoposto spunta un semaforo da gara e in fondo al rettilineo
-- si stende una linea del traguardo a scacchi. Le luci si accendono una alla volta, ROSSO... GIALLO...
-- (intanto la corsia brilla a terra) e al VERDE la macchina parte a razzo con le fiamme dagli scarichi,
-- travolgendo chi e' sulla corsia. Taglia il traguardo fra i coriandoli ("TRAGUARDO!") e chi stava
-- sulla linea a scacchi viene sbalzato via dallo spostamento d'aria.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local LIGHTS = { Color3.fromRGB(255, 40, 40), Color3.fromRGB(255, 210, 40), Color3.fromRGB(60, 255, 90) }
	local WORDS = { "ROSSO...", "GIALLO...", "VERDE!" }
	local FLAME = Color3.fromRGB(255, 140, 40)

	local function race(me, t, rec)
		local model = me.model
		if not (model and model.Parent and t and t.alive and S.alive(rec)) then
			return false
		end
		local item = rec.item
		local k = S.mul(item)
		local c = G.fxColor(item.fx, FLAME)
		S.hold(me, 3.2)
		local dir = G.flatDir(me.pos, G.pos(t))
		me.facing = dir
		local side = Vector3.new(-dir.Z, 0, dir.X)
		local start = me.pos
		local len = math.clamp((G.pos(t) - start).Magnitude + 10, 16, 30)
		local finish = S.ground(start + dir * len)

		-- 1) semaforo (palo + tre luci spente) e traguardo a scacchi
		local base = S.ground(start + side * 3.5)
		local pole = S.part({ size = Vector3.new(0.4, 5, 0.4), cf = CFrame.new(base + UP * 2.5), color = Color3.fromRGB(40, 40, 45), life = 3.2 })
		local lamps = {}
		for i = 1, 3 do
			lamps[i] = S.part({ size = Vector3.new(0.8, 0.8, 0.8), shape = "Ball", pos = base + UP * (5.8 - (i - 1) * 0.9) - side * 0.1, color = Color3.fromRGB(50, 50, 50), life = 3.2 })
		end
		local tiles = {}
		for i = -3, 2 do
			tiles[#tiles + 1] = S.part({ size = Vector3.new(1.5, 0.1, 1.5), cf = S.face(finish + side * (i * 1.5 + 0.75) + UP * 0.06, dir), color = (i % 2 == 0) and Color3.new(1, 1, 1) or Color3.new(0.05, 0.05, 0.05), life = 3.6 })
		end
		for i = 1, 4 do
			S.warn(S.ground(start + dir * (len * i / 4)), 3, 1.2, LIGHTS[1])
		end

		for i = 1, 3 do
			S.seq({
				{ (i - 1) * 0.4, function()
					if lamps[i].Parent then
						lamps[i].Color = LIGHTS[i]
						lamps[i].Material = Enum.Material.Neon
						S.say(pole, WORDS[i], LIGHTS[i], 0.45)
					end
				end },
			})
		end

		S.seq({
			-- 2) partenza a razzo con le fiamme dagli scarichi
			{ 1.2, function()
				if not (me.alive and S.alive(rec)) then
					return
				end
				S.fx("dash", { model = model, c = c })
				local flames = {
					S.part({ size = Vector3.new(0.6, 0.6, 2), color = c, neon = true, transp = 0.2, life = 0.8 }),
					S.part({ size = Vector3.new(0.6, 0.6, 2), color = c, neon = true, transp = 0.2, life = 0.8 }),
				}
				local prev = start
				local seen = {}
				S.anim(0.6, function(a)
					if not me.alive then
						return
					end
					local p = S.ground(start:Lerp(finish + dir * 2, a * a))
					me.pos = p
					me.facing = dir
					for j = 1, 2 do
						if flames[j].Parent then
							flames[j].CFrame = S.face(p + UP * 0.8 - dir * 3 + side * ((j == 1) and 0.6 or -0.6), dir)
						end
					end
					S.sweep(me, prev + UP, p + UP, 2.5, 9 * k, { knock = 55, fx = item.fx, bag = rec }, seen)
					prev = p
				end, function()
					-- 3) traguardo: coriandoli e spostamento d'aria
					S.show("confetti", finish + UP * 2, { c = Color3.new(1, 1, 1), c2 = LIGHTS[3], n = 20 })
					S.show("label", finish + UP * 5, { tx = "TRAGUARDO!", c = LIGHTS[3] })
					if me.alive then
						S.hit(me, finish, 5, 4 * k, { knock = 70, skip = seen, bag = rec })
					end
				end)
			end },
		})
		return true
	end

	return {
		onUnit = function(u, rec)
			u.special = {
				every = 7,
				range = 24,
				pause = 3,
				fn = function(me, t)
					return race(me, t, rec)
				end,
			}
		end,
	}
end
