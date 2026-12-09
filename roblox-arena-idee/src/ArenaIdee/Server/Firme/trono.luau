-- TRONO (stella F, cavalcatura): il trono saltella sui sudditi come sempre, ma ogni tanto si ferma e
-- emana un DECRETO REALE: dallo schienale si srotola per terra una lunga pergamena fino al nemico (la
-- corsia d'avviso), "PER DECRETO REALE...!". Sopra il nemico scende un enorme timbro d'oro con la corona
-- che si alza e si abbassa due volte ("TOC... TOC..."), poi "TIMBRATO!": lo schiaccia e gli lascia sotto i
-- piedi un sigillo di ceralacca rossa che lo tiene incollato. Poi la pergamena si riavvolge di scatto.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local PAPER = Color3.fromRGB(235, 215, 165)
	local GOLD = Color3.fromRGB(240, 190, 50)
	local WAX = Color3.fromRGB(170, 20, 30)

	local function decree(me, t, rec)
		if me.busy or not (me.model and t and t.alive and S.alive(rec)) then
			return false
		end
		local item = rec.item
		local k = S.mul(item)
		local c = G.fxColor(item.fx, item.colors[1] or GOLD)
		me.busy = true
		me.dash = nil
		S.hold(me, 3)
		local A = me.pos
		local P = S.ground(G.pos(t))
		local dir = G.flatDir(A, P)
		local L = math.max(2, (P - A).Magnitude)
		me.facing = dir
		S.say(me.model, "PER DECRETO REALE...!", c, 1.2)
		-- la pergamena che si srotola (il rotolo corre in avanti)
		local sheet = S.part({ size = Vector3.new(3, 0.08, 0.2), color = PAPER, mat = "Fabric", life = 2.8 })
		local roll = S.part({ shape = "Cylinder", size = Vector3.new(3.4, 0.7, 0.7), color = PAPER, life = 2.8 })
		local function unroll(f)
			local len = math.max(0.2, L * f)
			if sheet.Parent then
				sheet.Size = Vector3.new(3, 0.08, len)
				sheet.CFrame = S.face(A + dir * (len / 2) + UP * 0.1, dir)
			end
			if roll.Parent then
				roll.CFrame = S.face(A + dir * len + UP * 0.35, dir) * CFrame.Angles(0, math.pi / 2, 0) * CFrame.Angles(-f * L, 0, 0)
			end
		end
		S.anim(0.6, function(a)
			unroll(S.ease.out(a))
		end)
		S.warn(P, 4.5, 1.3, c)
		-- il timbro d'oro: manico, disco e tre punte della corona
		local stamp = {}
		stamp[1] = S.part({ shape = "Cylinder", size = Vector3.new(3, 0.8, 0.8), color = Color3.fromRGB(110, 60, 30), life = 2.6 })
		stamp[2] = S.part({ shape = "Cylinder", size = Vector3.new(0.8, 5, 5), color = GOLD, mat = "Metal", life = 2.6 })
		for i = 1, 3 do
			stamp[2 + i] = S.part({ shape = "Wedge", size = Vector3.new(0.5, 1, 1.2), color = GOLD, mat = "Metal", life = 2.6 })
		end
		local function stampAt(y)
			local base = P + UP * y
			stamp[1].CFrame = CFrame.new(base + UP * 2) * CFrame.Angles(0, 0, math.pi / 2)
			stamp[2].CFrame = CFrame.new(base) * CFrame.Angles(0, 0, math.pi / 2)
			for i = 1, 3 do
				stamp[2 + i].CFrame = S.face(base + UP * 0.8 + dir * ((i - 2) * 1.4), dir)
			end
		end
		stampAt(14)
		S.anim(1.3, function(a)
			-- scende, poi due colpetti a vuoto "TOC... TOC..."
			local y = 14 - 8 * S.ease.out(math.min(1, a * 2.5)) - math.max(0, math.sin(math.max(0, a - 0.4) * math.pi * 3.3)) * 2
			if stamp[2].Parent then
				stampAt(y)
			end
		end)
		G.after(0.6, function()
			if me.alive then
				S.say(P + UP * 9, "TOC... TOC...", GOLD, 0.7)
			end
		end, "timbro")
		S.seq({
			{ 1.3, function()
				if not (me.alive and S.alive(rec)) then
					return
				end
				S.anim(0.12, function(a)
					if stamp[2].Parent then
						stampAt(6 - 5.6 * a)
					end
				end, function()
					S.show("label", P + UP * 5, { tx = "TIMBRATO!", c = WAX })
					S.shake(P, 0.9)
					S.fx("thud", { pos = P, r = 4.5 })
					local _, list = S.hit(me, P, 4.5, 10 * k, { knock = 15, up = 6, fx = item.fx, bag = rec })
					S.part({ shape = "Cylinder", size = Vector3.new(0.15, 4.2, 4.2), cf = CFrame.new(P + UP * 0.08) * CFrame.Angles(0, 0, math.pi / 2), color = WAX, life = 1.8 })
					for i = 1, #list do
						S.status(list[i].u, "glue", 1.2, 1, me)
					end
				end)
			end },
			{ 1.9, function()
				for i = 1, #stamp do
					S.fade(stamp[i], 0.4)
				end
				S.anim(0.25, function(a)
					unroll(1 - a)
				end, function()
					S.remove(sheet)
					S.remove(roll)
				end)
			end },
			{ 2.4, function()
				me.busy = nil
				S.release(me)
			end },
		})
		return true
	end

	return {
		onUnit = function(u, rec)
			u.special = { every = 7, range = 35, pause = 1, next = G.now() + 0.3, fn = function(me, target)
				return decree(me, target, rec)
			end }
		end,
	}
end
