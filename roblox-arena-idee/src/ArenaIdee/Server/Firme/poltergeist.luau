-- POLTERGEIST (stella F, forza): il fantasma dispettoso apparecchia sotto i piedi del nemico una
-- tovaglia a quadri con piatti e tazza che tintinnano a mezz'aria ("TIN TIN TIN", la tovaglia e'
-- l'avviso). Poi fa il famoso trucco della tovaglia, ma al contrario: "ZAC!", la tira via di colpo e chi
-- ci stava sopra gira su se stesso, confuso. I piatti restano sospesi un attimo... e gli piovono in testa: CRASH!
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local RED = Color3.fromRGB(200, 40, 50)
	local WHITE = Color3.fromRGB(250, 250, 245)
	local GHOST = Color3.fromRGB(190, 220, 255)

	local function trick(me, t, rec)
		if me.busy or not (me.model and t and t.alive and S.alive(rec)) then
			return false
		end
		local item = rec.item
		local k = S.mul(item)
		local c = G.fxColor(item.fx, item.colors[3] or Color3.fromRGB(170, 120, 230))
		me.busy = true
		S.hold(me, 2.6)
		local P = S.ground(G.pos(t))
		local pull = G.flatDir(P, me.pos)
		local side = Vector3.new(-pull.Z, 0, pull.X)
		-- la tovaglia: fondo rosso e quattro quadri bianchi
		local cloth = {}
		cloth[1] = { S.part({ size = Vector3.new(8, 0.12, 8), color = RED, mat = "Fabric", life = 2.6 }), Vector3.new() }
		local n = 1
		for gx = 0, 1 do
			for gz = 0, 1 do
				if (gx + gz) % 2 == 0 then
					n = n + 1
					cloth[n] = { S.part({ size = Vector3.new(3.9, 0.14, 3.9), color = WHITE, mat = "Fabric", life = 2.6 }), side * (gx * 4 - 2) + pull * (gz * 4 - 2) }
				end
			end
		end
		local off = 0
		local function place()
			for i = 1, #cloth do
				local p = cloth[i][1]
				if p.Parent then
					p.CFrame = S.face(P + UP * 0.1 + cloth[i][2] + pull * off, pull)
				end
			end
		end
		place()
		-- piatti e tazza che tintinnano sospesi
		local dishes = {}
		for i = 1, 4 do
			local cup = i == 4
			dishes[i] = S.part({ shape = "Cylinder", size = cup and Vector3.new(1, 0.8, 0.8) or Vector3.new(0.2, 1.8, 1.8), color = WHITE, mat = "Glass", life = 2.6 })
		end
		local fall = false
		S.loop(function(dt, time)
			if fall or not dishes[1].Parent then
				return false
			end
			for i = 1, 4 do
				local a = i * math.pi / 2 + time * 2
				dishes[i].CFrame = CFrame.new(P + UP * (3 + math.sin(time * 25 + i) * 0.15) + Vector3.new(math.cos(a), 0, math.sin(a)) * 2) * CFrame.Angles(0, 0, math.pi / 2)
			end
			return true
		end, 3)
		S.say(me.model, "UUUH... MAGIA!", GHOST, 0.9)
		S.say(P + UP * 5, "TIN TIN TIN", WHITE, 0.8)
		S.warn(P, 5, 0.8, c)
		S.seq({
			{ 0.8, function()
				if not (me.alive and S.alive(rec)) then
					return
				end
				S.show("label", P + UP * 4, { tx = "ZAC!", c = RED })
				S.anim(0.25, function(a)
					off = a * 14
					place()
				end)
				local _, list = S.hit(me, P, 5, 5 * k, { knock = 5, up = 10, fx = item.fx, bag = rec })
				for i = 1, #list do
					S.status(list[i].u, "confuse", 1.5, 1, me)
					S.show("glyphs", list[i].u, { tx = "?", c = c, n = 5, mode = "spin", dur = 1.2 })
				end
				S.warn(P, 3.5, 0.6, WHITE)
			end },
			{ 1.4, function()
				fall = true
				for i = 1, 4 do
					local d = dishes[i]
					if d.Parent then
						S.fly(d, d.Position, P + UP * 1.5, 0.2 + i * 0.03, 0, function()
							S.remove(d)
						end, 1)
					end
				end
			end },
			{ 1.65, function()
				if not (me.alive and S.alive(rec)) then
					return
				end
				S.show("label", P + UP * 5, { tx = "CRASH!", c = WHITE })
				S.show("props", P + UP, { c = WHITE, c2 = GHOST, n = 12, mode = "wedge" })
				S.hit(me, P, 3.5, 5 * k, { knock = 20, fx = item.fx, bag = rec })
			end },
			{ 2.2, function()
				me.busy = nil
				S.release(me)
			end },
		})
		return true
	end

	return {
		onUnit = function(u, rec)
			u.special = { every = 7, range = 30, pause = 1, next = G.now() + 0.3, fn = function(me, target)
				return trick(me, target, rec)
			end }
		end,
	}
end
