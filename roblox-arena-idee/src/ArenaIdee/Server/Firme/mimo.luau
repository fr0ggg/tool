-- MIMO (stella D, creatura): il mimo fa da muro come sempre. In piu' la sua SCATOLA INVISIBILE: muto
-- ("..."), alza le mani e "tasta" l'aria davanti a se'; attorno al nemico si accende un cerchio e
-- compaiono per un attimo i contorni di quattro pareti di vetro che si chiudono ("TOC!"): il nemico ci
-- sbatte contro e resta bloccato. Poi il mimo afferra una corda che non c'e' e tira, una mano dopo
-- l'altra: la scatola scivola verso di lui. Sotto i suoi piedi si accende il cerchio, la scatola si
-- rompe con uno schiocco e il mimo fa un inchino silenzioso ("*inchino*").
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local GLASS = Color3.fromRGB(220, 235, 255)
	local INK = Color3.fromRGB(30, 30, 35)

	local function boxTrick(me, t, rec)
		local model = me.model
		if not (model and model.Parent and t and t.alive and S.alive(rec)) then
			return false
		end
		local item = rec.item
		local k = S.mul(item)
		S.hold(me, 4.2)
		me.facing = G.flatDir(me.pos, G.pos(t))
		-- 1) mani in alto che tastano il vetro
		S.say(model, "...", INK, 1)
		S.pose(model, "ArmL", CFrame.Angles(math.rad(-90), 0, math.rad(-10)), 0.3)
		S.pose(model, "ArmR", CFrame.Angles(math.rad(-90), 0, math.rad(10)), 0.3)
		local c = S.ground(G.pos(t))
		S.warn(c, 3.5, 0.7, GLASS)
		local walls = {}
		S.seq({
			{ 0.7, function()
				if not (S.alive(rec) and me.alive) then
					return
				end
				for i = 1, 4 do
					walls[i] = S.part({ size = Vector3.new(6, 6, 0.3), color = GLASS, mat = "Glass", transp = 0.75, life = 3.4 })
				end
				S.show("label", c + UP * 6, { tx = "TOC!", c = GLASS })
				S.hit(me, c, 3.5, 5 * k, { knock = 0, stun = 1.4, bag = rec })
			end },
			-- 2) la corda immaginaria: tira una mano dopo l'altra
			{ 1.2, function()
				if not me.alive then
					return
				end
				local start = c
				local goal = S.ground(me.pos + me.facing * 4)
				local caught = S.targets(me.team, c, 3.5)
				local rope = S.part({ size = Vector3.new(0.15, 0.15, 1), color = GLASS, transp = 0.5, life = 2 })
				S.anim(1.6, function(a)
					if not me.alive then
						return
					end
					local tug = math.floor(a * 4)
					local up = tug % 2 == 0
					S.pose(model, "ArmL", CFrame.Angles(math.rad(up and -110 or -60), 0, 0), 0.15)
					S.pose(model, "ArmR", CFrame.Angles(math.rad(up and -60 or -110), 0, 0), 0.15)
					local p = start:Lerp(goal, S.ease.inOut(a))
					for i = 1, 4 do
						if walls[i] and walls[i].Parent then
							local ang = (i - 1) * math.pi / 2
							local off = Vector3.new(math.sin(ang), 0, math.cos(ang)) * 3
							walls[i].CFrame = CFrame.lookAt(p + off + UP * 3, p + UP * 3)
							walls[i].Transparency = 0.7 + 0.25 * math.abs(math.sin(a * 12 + i))
						end
					end
					for j = 1, #caught do
						local o = caught[j].u
						if o.alive and o.root then
							G.knock(o, (p - G.pos(o)) * 6 + UP * 2)
						end
					end
					local hand = me.pos + UP * 3 + me.facing * 1.5
					if rope.Parent then
						rope.Size = Vector3.new(0.15, 0.15, math.max(0.5, (p + UP * 3 - hand).Magnitude))
						rope.CFrame = CFrame.lookAt((hand + p + UP * 3) / 2, p + UP * 3)
					end
				end)
				S.say(model, "( tira... )", INK, 1.4)
				S.warn(goal, 4, 1.6, GLASS)
			end },
			-- 3) la scatola si rompe davanti a lui, poi l'inchino
			{ 2.85, function()
				for i = 1, 4 do
					if walls[i] then
						S.remove(walls[i])
					end
				end
				if not (me.alive and S.alive(rec)) then
					return
				end
				local goal = S.ground(me.pos + me.facing * 4)
				S.show("props", goal + UP * 3, { c = GLASS, n = 8, mode = "wedge" })
				S.hit(me, goal, 4, 9 * k, { knock = 55, fx = item.fx, bag = rec })
				S.pose(model, "ArmL", CFrame.new(), 0.3)
				S.pose(model, "ArmR", CFrame.Angles(math.rad(-40), 0, 0), 0.3)
				S.pose(model, "Head", CFrame.Angles(math.rad(-35), 0, 0), 0.3)
				S.show("label", model, { tx = "*inchino*", c = INK })
				G.after(0.9, function()
					if model.Parent then
						S.pose(model, "ArmR", CFrame.new(), 0.3)
						S.pose(model, "Head", CFrame.new(), 0.3)
					end
				end, "mimo")
			end },
		})
		return true
	end

	return {
		onUnit = function(u, rec)
			u.special = {
				every = 7,
				range = 22,
				pause = 3.6,
				next = G.now() + 0.8,
				fn = function(me, t)
					return boxTrick(me, t, rec)
				end,
			}
		end,
	}
end
