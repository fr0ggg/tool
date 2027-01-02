-- PLASTILINA (stella F, trappola): una pallina di pongo rimbalza davanti a te ("PONGO!") e si rimodella da
-- sola tre volte, sempre sopra il nemico e sempre col suo cerchio d'avviso: prima diventa un CUBO che gli
-- salta in testa ("TUMP!"), poi una MOLLA che spunta da terra e lo lancia in aria ("BOING!"), e alla fine
-- si spiaccica in una FRITTELLA gigante che lo incolla al pavimento ("SPLAT!").
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local GREEN = Color3.fromRGB(90, 200, 90)
	local PINK = Color3.fromRGB(255, 130, 190)

	local function clay(rec)
		local u = S.owner(rec)
		if not (u and u.alive and S.alive(rec)) then
			return
		end
		local item = rec.item
		local k = S.mul(item)
		local c1 = item.colors[1] or GREEN
		local c2 = item.colors[2] or PINK
		local wc = G.fxColor(item.fx, c2)
		local sz = math.clamp(item.size or 1, 0.8, 1.5)
		local t = S.enemy(u, 60)
		local function spot()
			if t and t.alive then
				return S.ground(G.pos(t))
			end
			return S.front(u, 12, rec.ps.aim)
		end
		local cur = S.front(u, 4, rec.ps.aim)
		local blob = S.part({ shape = "Ball", size = Vector3.new(1.6, 1.6, 1.6), cf = CFrame.new(cur + UP * 0.8), color = c1, life = 5 })
		S.say(blob, "PONGO!", c2, 0.8)
		-- 1) CUBO che salta in testa
		local at1 = spot()
		S.warn(at1, 3 * sz, 0.8, wc)
		S.seq({ { 0.15, function()
			S.remove(blob)
			local cube = S.part({ size = Vector3.new(2.4, 2.4, 2.4) * sz, color = c1, life = 1.4 })
			S.fly(cube, cur + UP * 1.2, at1 + UP * 1.2 * sz, 0.65, 8, function()
				if u.alive and S.alive(rec) then
					S.show("label", at1 + UP * 4, { tx = "TUMP!", c = c1 })
					S.fx("thud", { pos = at1, r = 3 })
					S.hit(u, at1, 3 * sz, 6 * k, { knock = 15, stun = 0.5, fx = item.fx, bag = rec })
				end
				S.fade(cube, 0.5)
			end, 1)
		end } })
		-- 2) MOLLA che spunta da terra sotto il nemico
		local at2
		S.seq({
			{ 1.0, function()
				at2 = spot()
				S.warn(at2, 2.5 * sz, 0.6, wc)
				S.part({ shape = "Cylinder", size = Vector3.new(0.12, 2.4 * sz, 2.4 * sz), cf = CFrame.new(at2 + UP * 0.06) * CFrame.Angles(0, 0, math.pi / 2), color = c2, life = 0.8 })
			end },
			{ 1.6, function()
				if not (u.alive and S.alive(rec)) then
					return
				end
				local coils = {}
				for i = 1, 4 do
					coils[i] = S.part({ shape = "Cylinder", size = Vector3.new(0.5, 2 * sz, 2 * sz), color = (i % 2 == 0) and c1 or c2, life = 1.2 })
				end
				S.anim(0.25, function(a)
					local h = 6 * sz * S.ease.back(a)
					for i = 1, 4 do
						if coils[i].Parent then
							coils[i].CFrame = CFrame.new(at2 + UP * (h * i / 4)) * CFrame.Angles(0, 0, math.pi / 2)
						end
					end
				end, function()
					for i = 1, 4 do
						S.fade(coils[i], 0.6)
					end
				end)
				S.show("label", at2 + UP * 6, { tx = "BOING!", c = c2 })
				S.hit(u, at2, 2.5 * sz, 4 * k, { knock = 5, up = 45, fx = item.fx, bag = rec })
			end },
		})
		-- 3) FRITTELLA gigante che incolla
		S.seq({
			{ 1.95, function()
				local at3 = spot()
				local R = 5 * sz
				S.warn(at3, R, 0.75, wc)
				local pan = S.part({ shape = "Ball", size = Vector3.new(2, 2, 2), color = c1, life = 4 })
				local stripe = S.part({ shape = "Ball", size = Vector3.new(1.2, 1.2, 1.2), color = c2, life = 4 })
				local top = at3 + UP * 14
				S.anim(0.75, function(a)
					if pan.Parent then
						local p = top:Lerp(at3 + UP * 1, a * a)
						pan.CFrame = CFrame.new(p)
						stripe.CFrame = CFrame.new(p + UP * 0.6)
					end
				end, function()
					if not (u.alive and S.alive(rec)) then
						S.remove(pan)
						S.remove(stripe)
						return
					end
					-- si spiaccica: diventa un disco largo e basso
					pan.Shape = Enum.PartType.Cylinder
					stripe.Shape = Enum.PartType.Cylinder
					pan.Size = Vector3.new(0.4, R * 2, R * 2)
					stripe.Size = Vector3.new(0.45, R, R)
					pan.CFrame = CFrame.new(at3 + UP * 0.2) * CFrame.Angles(0, 0, math.pi / 2)
					stripe.CFrame = CFrame.new(at3 + UP * 0.22) * CFrame.Angles(0, 0, math.pi / 2)
					S.show("label", at3 + UP * 4, { tx = "SPLAT!", c = c2, size = 1.3 })
					S.shake(at3, 0.8)
					local n, list = S.hit(u, at3, R, 8 * k, { knock = 0, fx = item.fx, bag = rec })
					for i = 1, math.min(#list, 4) do
						local o = list[i].u
						S.status(o, "glue", 2, 1, u)
						S.show("label", G.pos(o) + UP * 4, { tx = "INCOLLATO!", c = c1, size = 0.8 })
					end
					S.fade(pan, 2.2)
					S.fade(stripe, 2.2)
				end)
			end },
		})
	end

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			rec.life = 5.5
			rec.expires = G.now() + 5.5
			S.seq({ { 0.25, function()
				clay(rec)
			end } })
		end,
	}
end
