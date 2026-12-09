-- TARTUFO (stella J, summon): il maiale da tartufi carica come sempre. Ogni tanto si ferma col naso per
-- aria: "SNIFF... SNIFF?". Una scia di profumo dorato porta fino al nemico, sotto di lui la terra si gonfia
-- (il cerchio) e il maiale si convince che LUI sia il tartufo: "TARTUFO!!!". Corre, ci infila il grugno sotto
-- e lo sbalza in aria scavando "SCAV SCAV!". Poi lo annusa deluso: "PUAH! Non sei un tartufo...".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local PINK = Color3.fromRGB(245, 160, 170)
	local SCENT = Color3.fromRGB(230, 190, 90)
	local DIRT = Color3.fromRGB(110, 75, 45)

	local function hunt(me, t, rec)
		local model = me.model
		if me.digging or not (model and model.Parent and t and t.alive and S.alive(rec)) then
			return false
		end
		local item = rec.item
		local k = S.mul(item)
		local cP = item.colors[1] or PINK
		local c = G.fxColor(item.fx, SCENT)
		me.digging = true
		S.hold(me, 2.6)
		me.facing = G.flatDir(me.pos, G.pos(t))
		S.say(model, "SNIFF... SNIFF?", cP, 0.7)
		S.show("glyphs", me.pos + UP * 3, { tx = "?", c = SCENT, n = 3, mode = "rise" })
		S.pose(model, "Tail", CFrame.Angles(0, math.rad(40), 0), 0.15)
		-- la scia di profumo fino al nemico
		local tp = G.pos(t)
		for i = 1, 4 do
			G.after(i * 0.08, function()
				S.show("sparkle", me.pos:Lerp(tp, i / 5) + UP * 1, { c = SCENT, n = 2 })
			end, "tartufo scia")
		end
		local P
		local mound
		S.seq({
			{ 0.45, function()
				if not (me.alive and t.alive and S.alive(rec)) then
					return
				end
				P = S.ground(G.pos(t))
				me.facing = G.flatDir(me.pos, P)
				S.warn(P, 3.5, 0.95, c)
				mound = S.part({ shape = "Ball", size = Vector3.new(4, 1.2, 4), color = DIRT, mat = "Ground", life = 2.2, cf = CFrame.new(P) })
				S.anim(0.9, function(a)
					if mound.Parent then
						mound.CFrame = CFrame.new(P + UP * (0.2 * a + math.sin(a * 40) * 0.08))
					end
				end)
				S.say(model, "TARTUFO!!!", SCENT, 0.7)
				S.show("glyphs", me.pos + UP * 3, { tx = "!!", c = SCENT, n = 3, mode = "burst" })
				S.pose(model, "Tail", CFrame.Angles(0, math.rad(-40), 0), 0.1)
			end },
			{ 0.85, function()
				if not (me.alive and P) then
					return
				end
				local from = me.pos
				local to = P - G.flatDir(from, P) * 1.5
				S.anim(0.4, function(a)
					if me.alive then
						me.pos = S.ground(from:Lerp(to, S.ease.inOut(a)))
					end
				end)
			end },
			{ 1.3, function()
				if not (me.alive and P and S.alive(rec)) then
					return
				end
				S.show("label", P + UP * 6, { tx = "SCAV SCAV!", c = DIRT, size = 1.1 })
				S.show("props", P + UP, { c = DIRT, n = 8, mode = "cube" })
				S.fx("uproot", { pos = P, r = 3.5 })
				S.hit(me, P, 3.5, 9 * k, { knock = 10, up = 30, fx = item.fx, bag = rec })
				if mound and mound.Parent then
					S.fade(mound, 0.5)
				end
			end },
			{ 1.9, function()
				if me.alive and model.Parent then
					S.say(model, "PUAH! Non sei un tartufo...", cP, 1.1)
					S.show("smoke", me.pos + UP * 2, { c = Color3.fromRGB(160, 200, 120), n = 2, r = 0.8 })
					S.pose(model, "Tail", CFrame.new(), 0.2)
				end
			end },
			{ 2.6, function()
				me.digging = nil
			end },
		})
		return true
	end

	return {
		onUnit = function(u, rec)
			u.special = {
				every = 6,
				range = 32,
				pause = 2.4,
				next = G.now() + 0.4,
				fn = function(me, t)
					return hunt(me, t, rec)
				end,
			}
		end,
	}
end
