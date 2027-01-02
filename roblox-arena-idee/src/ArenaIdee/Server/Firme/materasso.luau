-- MATERASSO (stella E, potere): la cupola normale resta. In piu' un materasso trapuntato si alza in
-- piedi davanti a te come un muro molle ("PUFF!"). Ogni colpo parato lo fa ondeggiare ("BOING!") e si
-- accende un bottone della trapunta: alla terza botta (o dopo un attimo, se nessuno picchia) il materasso
-- si piega all'indietro come una molla carica (avviso a terra davanti) e poi SCATTA in avanti:
-- "SBOIIING!", chi c'e' davanti vola via lontano. Poi il materasso crolla a terra e sparisce.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local CLOTH = Color3.fromRGB(240, 245, 255)
	local SKY = Color3.fromRGB(150, 200, 240)

	local function wall(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local c1 = item.colors[1] or CLOTH
		local c2 = item.colors[2] or SKY
		local fxc = G.fxColor(item.fx, c2)
		local sz = math.clamp(item.size or 1, 0.8, 1.5)
		local W, H = 6 * sz, 7 * sz
		local mat = S.part({ size = Vector3.new(W, H, 1.4), color = c1, mat = "Fabric", life = 7 })
		local stripes, buttons = {}, {}
		for i = 1, 3 do
			stripes[i] = S.part({ size = Vector3.new(W + 0.05, 0.3, 1.45), color = c2, mat = "Fabric", life = 7 })
			buttons[i] = S.part({ shape = "Ball", size = Vector3.new(0.6, 0.6, 0.6), color = c2, life = 7 })
		end
		S.say(mat, "PUFF!", c2, 0.7)
		local d = S.dir(u, ps.aim)
		local base = S.ground(G.pos(u) + d * 3.5)
		local rise, wob, bend = 0, 0, 0
		local hits = 0
		local fired = false
		local lastSh, lastHp = nil, 0

		local function draw()
			-- il materasso ruota attorno al bordo in basso (bend > 0: indietro, < 0: avanti)
			local pivot = CFrame.lookAt(base, base + d) * CFrame.Angles(-bend + math.sin(wob * 25) * wob * 0.12, 0, 0)
			local cf = pivot * CFrame.new(0, H / 2 * rise, 0)
			mat.CFrame = cf
			for i = 1, 3 do
				stripes[i].CFrame = cf * CFrame.new(0, (i - 2) * H * 0.3, 0)
				buttons[i].CFrame = cf * CFrame.new((i - 2) * W * 0.3, 0, -0.75)
			end
		end

		local function spring()
			fired = true
			local front = S.ground(base + d * 6 * sz)
			local R = 6 * sz
			S.warn(front, R, 0.7, fxc)
			S.say(mat, "SI CARICA...", c2, 0.7)
			S.anim(0.7, function(a)
				bend = 0.7 * S.ease.out(a)
			end, function()
				S.anim(0.15, function(a)
					bend = 0.7 - 2.1 * a
				end, function()
					if u.alive then
						S.show("label", front + UP * 5, { tx = "SBOIIING!", c = c2, size = 1.4 })
						S.fx("blast", { c = fxc, pos = front + UP * 2, r = R })
						S.hit(u, front, R, (8 + hits * 3) * k, { knock = 90, up = 30, fx = item.fx, bag = bag })
					end
					S.fade(mat, 0.6)
					for i = 1, 3 do
						S.fade(stripes[i], 0.6)
						S.fade(buttons[i], 0.6)
					end
				end)
			end)
		end

		S.anim(0.4, function(a)
			rise = S.ease.back(a)
		end)
		S.loop(function(dt, t)
			if not (u.alive and mat.Parent) then
				return false
			end
			wob = math.max(0, wob - dt * 1.5)
			if mat.Transparency < 0.05 then
				draw()
			end
			if fired then
				return true
			end
			-- ogni colpo parato dalla cupola fa ondeggiare il materasso
			local sh = u.shield
			if sh and sh == lastSh and sh.hp < lastHp then
				hits = hits + 1
				wob = 1
				S.show("label", mat.Position + UP * (H / 2 + 1), { tx = "BOING!", c = c2 })
				if buttons[hits] then
					buttons[hits].Material = Enum.Material.Neon
					buttons[hits].Color = fxc
				end
				if hits >= 3 then
					spring()
				end
			end
			lastSh = sh
			lastHp = sh and sh.hp or 0
			if t > 1.2 and not fired then
				spring()
			end
			return true
		end, 7)
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			wall(ps, item)
		end,
	}
end
