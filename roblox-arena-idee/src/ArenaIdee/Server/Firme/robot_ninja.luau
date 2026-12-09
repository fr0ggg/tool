-- ROBOT NINJA (stella D): le due ombre d'acciaio balzano come sempre, ma ogni tanto una si ferma con uno
-- scatto metallico ("ZZT ZZT!") e lancia in aria una nuvola di bulloni e rondelle che fa da fumo: sparisce
-- li' dentro. Un cerchio verde si accende sotto il nemico... e il robot ricompare ALLE SUE SPALLE: le
-- braccia si allungano come molle, lo sollevano in alto ("PRESO!") e lo sbattono a terra ("CLANG!").
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local STEEL = Color3.fromRGB(150, 155, 165)
	local NEON = Color3.fromRGB(80, 255, 120)

	local function hide(model, on, store)
		for _, d in ipairs(model:GetDescendants()) do
			if d:IsA("BasePart") then
				if on then
					store[d] = d.Transparency
					d.Transparency = 1
				elseif store[d] then
					d.Transparency = store[d]
				end
			end
		end
	end

	local function vanish(me, t, rec)
		local model = me.model
		if not (model and model.Parent and t and t.alive and S.alive(rec)) then
			return false
		end
		local item = rec.item
		local k = S.mul(item)
		local c = G.fxColor(item.fx, item.colors[2] or NEON)
		local h = math.clamp(me.height or 5, 3, 10)
		S.hold(me, 3.2)
		S.say(model, "ZZT ZZT!", c, 0.7)
		-- la nuvola di bulloni
		local p0 = me.pos
		S.show("smoke", p0 + UP * 2, { c = STEEL, n = 8, r = 5 })
		for i = 1, 9 do
			local a = i / 9 * math.pi * 2
			local bolt = S.part({ shape = (i % 2 == 0) and "Cylinder" or nil, size = Vector3.new(0.5, 0.35, 0.35), color = STEEL, mat = "Metal", life = 1.3 })
			local top = p0 + Vector3.new(math.cos(a) * 3, h * 0.8 + (i % 3), math.sin(a) * 3)
			S.fly(bolt, p0 + UP * h * 0.6, S.ground(top + Vector3.new(math.cos(a) * 3, 0, math.sin(a) * 3)), 1, h * 0.6, function()
				S.remove(bolt)
			end, 3)
		end
		local store = {}
		local tp, behind
		S.seq({
			{ 0.25, function()
				if not (me.alive and model.Parent) then
					return
				end
				hide(model, true, store)
				-- mira bloccata: il cerchio della presa
				tp = S.ground(t.alive and G.pos(t) or (p0 + me.facing * 8))
				behind = S.ground(tp + G.flatDir(p0, tp) * 3.5)
				S.warn(tp, 4, 0.75, c)
			end },
			{ 0.8, function()
				if not (me.alive and model.Parent and tp) then
					return
				end
				me.pos = behind
				me.facing = G.flatDir(behind, tp)
				hide(model, false, store)
				S.fx("blink", { c = c, from = p0, to = behind })
				S.pose(model, "ArmL", CFrame.Angles(math.rad(-90), 0, 0), 0.15)
				S.pose(model, "ArmR", CFrame.Angles(math.rad(-90), 0, 0), 0.15)
				-- braccia a molla che si allungano verso il nemico
				local arms = {}
				for i = 1, 2 do
					arms[i] = S.part({ shape = "Cylinder", size = Vector3.new(1, 0.4, 0.4), color = c, neon = true, life = 1.9 })
				end
				local held = {}
				S.anim(1.8, function(a)
					if not me.alive then
						return
					end
					local sd = Vector3.new(-me.facing.Z, 0, me.facing.X)
					local lift = (a < 0.15 or a > 0.75) and 0 or math.min(1, (a - 0.15) / 0.3)
					for i = 1, 2 do
						local s = (i == 1) and -1 or 1
						local sh = me.pos + UP * (h * 0.65) + sd * (s * h * 0.2)
						local hand = tp + sd * (s * 0.8) + UP * (2 + lift * 6)
						if a < 0.15 then
							hand = sh:Lerp(hand, a / 0.15)
						end
						local L = math.max(0.3, (hand - sh).Magnitude)
						arms[i].Size = Vector3.new(L, 0.4, 0.4)
						arms[i].CFrame = CFrame.lookAt((sh + hand) / 2, hand) * CFrame.Angles(0, math.pi / 2, 0)
					end
				end, function()
					S.remove(arms[1])
					S.remove(arms[2])
					if model.Parent then
						S.pose(model, "ArmL", CFrame.new(), 0.2)
						S.pose(model, "ArmR", CFrame.new(), 0.2)
					end
				end)
				local _, list = S.hit(me, tp, 4, 6 * k, { knock = 0, fx = item.fx, bag = rec })
				for i = 1, #list do
					held[i] = list[i].u
					S.status(list[i].u, "lift", 1.1, 1, me)
				end
				if #list > 0 then
					S.show("label", tp + UP * 6, { tx = "PRESO!", c = c })
				end
				S.warn(tp, 5, 1.1, c)
			end },
			{ 1.9, function()
				if not (me.alive and S.alive(rec) and tp) then
					return
				end
				S.fx("thud", { pos = tp, r = 5 })
				S.shake(tp, 0.7)
				S.show("label", tp + UP * 3, { tx = "CLANG!", c = STEEL })
				S.hit(me, tp, 5, 7 * k, { knock = 40, up = 15, fx = item.fx, bag = rec })
			end },
			{ 2.7, function()
				-- per sicurezza: mai restare invisibile
				if model.Parent then
					hide(model, false, store)
				end
			end },
		})
		return true
	end

	return {
		onUnit = function(u, rec)
			rec.ninjaN = (rec.ninjaN or 0) + 1
			u.special = {
				every = 8,
				range = 24,
				pause = 2.6,
				next = G.now() + 0.8 + (rec.ninjaN - 1) * 3.5,
				fn = function(me, t)
					return vanish(me, t, rec)
				end,
			}
		end,
	}
end
