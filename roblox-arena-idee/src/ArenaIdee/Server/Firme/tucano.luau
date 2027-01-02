-- TUCANO (stella E, creatura): spara frutti come sempre. Ogni tanto si ferma, fa "TOC!" col beccone
-- (che si apre e si chiude) e sputa tre frutti sempre nello stesso ordine, ognuno con il suo cerchio:
-- MANGO che rimbalza due volte verso il nemico, BANANA che resta a terra e fa scivolare chi la pesta,
-- COCCO che cade in testa e lascia le stelline. Alla fine: "TUCA-TUCA!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local MANGO = Color3.fromRGB(255, 170, 40)
	local BANANA = Color3.fromRGB(255, 230, 70)
	local COCO = Color3.fromRGB(110, 70, 40)
	local BEAK = Color3.fromRGB(255, 140, 30)

	local function toc(me, txt, c)
		local model = me.model
		if model and model.Parent then
			S.pose(model, "Jaw", CFrame.Angles(math.rad(35), 0, 0), 0.08)
			S.pose(model, "Head", CFrame.Angles(math.rad(-20), 0, 0), 0.08)
			S.say(model, txt, c, 0.6)
			G.after(0.18, function()
				if model.Parent then
					S.pose(model, "Jaw", CFrame.new(), 0.1)
					S.pose(model, "Head", CFrame.new(), 0.1)
				end
			end, "becco")
		end
	end

	local function volley(me, t, rec)
		local model = me.model
		if not (model and model.Parent and t and t.alive and S.alive(rec)) then
			return false
		end
		local item = rec.item
		local k = S.mul(item)
		local fx = item.fx
		S.hold(me, 2.8)
		local h = math.clamp(me.height or 2, 1.5, 6)
		local function beak()
			return G.pos(me) + me.facing * (h * 0.5) + UP * (h * 0.4)
		end
		-- 1) MANGO: rimbalza due volte (due cerchi)
		local tp = S.ground(G.pos(t))
		me.facing = G.flatDir(me.pos, tp)
		local p2 = S.ground(tp + me.facing * 5)
		toc(me, "TOC!", BEAK)
		S.warn(tp, 2.8, 0.6, MANGO)
		S.warn(p2, 2.8, 0.95, MANGO)
		G.after(0.3, function()
			if not (me.alive and S.alive(rec)) then
				return
			end
			local m = S.part({ shape = "Ball", size = Vector3.new(1.3, 1.1, 1.1), color = MANGO, life = 2 })
			S.fly(m, beak(), tp + UP * 0.5, 0.3, 3, function()
				S.hit(me, tp, 2.8, 4 * k, { knock = 12, fx = fx, bag = rec })
				S.show("label", tp + UP * 3, { tx = "BOING!", c = MANGO, size = 0.7 })
				S.fly(m, tp + UP * 0.5, p2 + UP * 0.5, 0.35, 3, function()
					S.hit(me, p2, 2.8, 4 * k, { knock = 20, fx = fx, bag = rec })
					S.fx("pop", { pos = p2, r = 2, c = MANGO })
					S.remove(m)
				end, 2)
			end, 2)
		end, "mango")
		-- 2) BANANA: resta a terra, chi la pesta scivola
		G.after(0.9, function()
			if not (me.alive and S.alive(rec) and t.alive) then
				return
			end
			local bp = S.ground(G.pos(t) + G.flatDir(me.pos, G.pos(t)) * 1.5)
			toc(me, "TOC TOC!", BEAK)
			S.warn(bp, 2.2, 0.6, BANANA)
			local b = S.part({ size = Vector3.new(1.8, 0.4, 0.5), color = BANANA, life = 3.5 })
			S.fly(b, beak(), bp + UP * 0.2, 0.4, 4, function()
				S.loop(function(dt, tt)
					if not (b.Parent and me.alive and S.alive(rec)) or tt > 2.6 then
						S.remove(b)
						return false
					end
					if tt > 0.2 and S.targets(me.team, bp, 2.2)[1] then
						local _, list = S.hit(me, bp, 2.4, 3 * k, { knock = 25, up = 18, fx = fx, bag = rec })
						for i = 1, #list do
							S.status(list[i].u, "confuse", 1, 1, me)
							S.show("label", list[i].u, { tx = "SCIVOLONE!", c = BANANA })
						end
						S.spin(b, 2, 0.4)
						S.fade(b, 0.4)
						return false
					end
					return true
				end, 3)
			end, 3)
		end, "banana")
		-- 3) COCCO: cade dall'alto in testa, stelline
		G.after(1.6, function()
			if not (me.alive and S.alive(rec) and t.alive) then
				return
			end
			local cp = S.ground(G.pos(t))
			toc(me, "TOC TOC TOC!", BEAK)
			S.warn(cp, 3, 0.75, COCO)
			local c = S.part({ shape = "Ball", size = Vector3.new(1.6, 1.6, 1.6), color = COCO, life = 2 })
			S.fly(c, beak(), cp + UP * 3, 0.75, 9, function()
				local _, list = S.hit(me, cp, 3, 6 * k, { knock = 10, fx = fx, bag = rec })
				for i = 1, #list do
					S.status(list[i].u, "stun", 0.9, 1, me)
					S.show("glyphs", list[i].u, { tx = "*", c = BANANA, n = 5, mode = "spin", dur = 1 })
				end
				S.show("label", cp + UP * 4, { tx = "TOC!", c = COCO, size = 1.2 })
				S.show("props", cp + UP * 2, { mode = "wedge", c = COCO, c2 = Color3.new(1, 1, 1), n = 6, r = 3, size = 0.5 })
				S.remove(c)
				if model.Parent then
					S.say(model, "TUCA-TUCA!", BEAK, 0.8)
				end
			end, 2)
		end, "cocco")
		return true
	end

	return {
		onUnit = function(u, rec)
			u.special = {
				every = 6,
				range = 30,
				pause = 1,
				next = G.now() + 0.6,
				fn = function(me, t)
					return volley(me, t, rec)
				end,
			}
		end,
	}
end
