-- CHIMERA (stella E, creatura): il leone morde come sempre, ma sulla schiena ha una testa di capra e
-- come coda un serpente. Le tre teste attaccano A TURNO e sopra la chimera si accende l'icona di chi
-- tocca: LEONE ruggisce a ventaglio e spinge via ("ROAAAR!"), CAPRA si allunga a testate sul nemico e
-- lo stordisce ("BEEE-BONK!"), SERPENTE scatta dalla coda e lo avvelena ("SSSS!"). Prima di ogni
-- colpo l'avviso a terra resta acceso almeno mezzo secondo.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local LION = Color3.fromRGB(255, 150, 40)
	local GOAT = Color3.fromRGB(200, 195, 185)
	local SNAKE = Color3.fromRGB(90, 190, 70)
	local TURN = { { "LEONE", LION }, { "CAPRA", GOAT }, { "SERPENTE", SNAKE } }

	-- testa di capra e serpente attaccate al corpo (si muovono con lui)
	local function decorate(me, rec)
		local goat = S.part({ size = Vector3.new(1, 1.1, 1.4), color = GOAT, life = 41 })
		local horn1 = S.part({ shape = "Wedge", size = Vector3.new(0.25, 1, 0.5), color = Color3.fromRGB(90, 80, 70), life = 41 })
		local horn2 = S.part({ shape = "Wedge", size = Vector3.new(0.25, 1, 0.5), color = Color3.fromRGB(90, 80, 70), life = 41 })
		local segs = {}
		for i = 1, 4 do
			segs[i] = S.part({ shape = "Ball", size = Vector3.new(0.8, 0.8, 0.8) * (1.1 - i * 0.08), color = SNAKE, life = 41 })
		end
		local all = { goat, horn1, horn2, segs[1], segs[2], segs[3], segs[4] }
		S.loop(function(dt, t)
			if not (me.alive and me.model and me.model.Parent and S.alive(rec)) then
				for i = 1, #all do
					S.remove(all[i])
				end
				return false
			end
			local h = S.height(me.model)
			local f = Vector3.new(me.facing.X, 0, me.facing.Z)
			if f.Magnitude < 0.01 then
				f = Vector3.new(0, 0, -1)
			end
			local base = CFrame.lookAt(me.pos, me.pos + f.Unit)
			local gp = me.goatOut or (base * CFrame.new(0, h * 0.95, h * 0.1)).Position
			local gcf = CFrame.lookAt(gp, gp + f.Unit)
			goat.CFrame = gcf
			horn1.CFrame = gcf * CFrame.new(-0.35, 0.7, 0.3) * CFrame.Angles(-0.5, 0, 0)
			horn2.CFrame = gcf * CFrame.new(0.35, 0.7, 0.3) * CFrame.Angles(-0.5, 0, 0)
			local tailRoot = (base * CFrame.new(0, h * 0.5, h * 0.55)).Position
			local tip = me.snakeOut or (base * CFrame.new(math.sin(t * 3) * 0.6, h * 1.05, h * 0.75)).Position
			for i = 1, 4 do
				segs[i].CFrame = CFrame.new(tailRoot:Lerp(tip, i / 4) + UP * math.sin(i * 1.3 + t * 4) * 0.2)
			end
			return true
		end, 40)
	end

	local function strike(me, t, rec)
		if not (me.model and t and t.alive and S.alive(rec)) then
			return false
		end
		local item = rec.item
		local k = S.mul(item)
		me.turn = ((me.turn or 0) % 3) + 1
		local name, c = TURN[me.turn][1], TURN[me.turn][2]
		local h = S.height(me.model)
		S.show("label", me.pos + UP * (h + 3), { tx = name, c = c, size = 0.9 })
		S.hold(me, 1.3)
		local to = S.ground(G.pos(t))
		local dir = G.flatDir(me.pos, to)
		if me.turn == 1 then
			for i = 1, 3 do
				S.warn(S.ground(me.pos + dir * (i * 4)), 2 + i, 0.6, c)
			end
			S.say(me.model, "ROAAAR!", c, 1)
			S.pose(me.model, "Tail", CFrame.Angles(0.8, 0, 0), 0.3)
			G.after(0.6, function()
				if me.alive and S.alive(rec) then
					S.fx("cone", { c = c, dir = dir, from = me.pos + UP * h * 0.6, range = 13 })
					S.cone(me, me.pos, dir, 13, 70, 6 * k, { knock = 55, fx = item.fx, bag = rec })
				end
			end, "chimera")
		else
			S.warn(to, 2.8, 0.6, c)
			S.say(me.model, me.turn == 2 and "BEEE..." or "SSSS...", c, 0.8)
			G.after(0.6, function()
				if not (me.alive and S.alive(rec)) then
					return
				end
				-- la testa si allunga fino al punto segnato e torna
				local from = me.pos + UP * h
				S.anim(0.35, function(a)
					local p = from:Lerp(to + UP * 1.5, math.sin(a * math.pi))
					if me.turn == 2 then
						me.goatOut = p
					else
						me.snakeOut = p
					end
				end, function()
					me.goatOut = nil
					me.snakeOut = nil
				end)
				G.after(0.17, function()
					if not (me.alive and S.alive(rec)) then
						return
					end
					if me.turn == 2 then
						S.show("label", to + UP * 4, { tx = "BEEE-BONK!", c = c })
						S.hit(me, to, 2.8, 6 * k, { knock = 35, stun = 0.8, fx = item.fx, bag = rec })
					else
						S.show("label", to + UP * 4, { tx = "SSSS!", c = c })
						local n, list = S.hit(me, to, 2.8, 5 * k, { knock = 10, slow = 2, fx = { poison = true }, bag = rec })
						for i = 1, #list do
							S.show("tint", list[i].u, { c = c, dur = 1.5 })
						end
					end
				end, "chimera")
			end, "chimera")
		end
		return true
	end

	return {
		onUnit = function(u, rec)
			decorate(u, rec)
			u.special = {
				every = 3.5,
				range = 22,
				pause = 1.3,
				fn = function(me, t)
					return strike(me, t, rec)
				end,
			}
		end,
	}
end
