-- GNOMO DA GIARDINO (stella D): i tre nanetti entrano immobili come statue ("..."). Quando un nemico
-- passa accanto, il nanetto si ferma e fa finta di guardare altrove; sotto il piede del nemico
-- compare un cerchietto, spunta un martelletto alzato... si gira di scatto e "TOC!": martellata sul
-- piede (il nemico saltella "AHIA!"). Poi si rigira e torna fermo come se niente fosse.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local WOOD = Color3.fromRGB(150, 100, 55)
	local IRON = Color3.fromRGB(150, 150, 165)
	local WHITE = Color3.new(1, 1, 1)
	local RED = Color3.fromRGB(255, 80, 70)

	local function bonk(me, t, rec)
		local model = me.model
		if not (model and model.Parent and t and t.alive and S.alive(rec)) then
			return false
		end
		local k = S.mul(rec.item)
		S.hold(me, 1.6)
		local foot = S.ground(G.pos(t))
		local toward = G.flatDir(me.pos, foot)
		local away = -toward
		me.facing = away
		S.say(model, "...", WHITE, 0.6)
		S.warn(foot, 2.5, 0.6, RED)
		local h = math.clamp(me.height or 2, 1.5, 5)
		local hammer = S.prop("hammer", "mallet", { WOOD, IRON }, h * 0.7)
		-- martelletto: alzato dietro la testa, poi giu' di colpo davanti
		S.anim(1.0, function(a)
			if not (hammer.Parent and model.Parent and me.alive) then
				return
			end
			local swing
			if a < 0.6 then
				swing = math.rad(-150) + math.sin(a * 30) * 0.1
			else
				swing = math.rad(-150) + math.rad(240) * S.ease.out(math.min(1, (a - 0.6) / 0.1))
			end
			S.place(hammer, S.cf(model) * CFrame.new(h * 0.3, h * 0.55, 0) * CFrame.Angles(-swing, 0, 0))
		end, function()
			S.remove(hammer)
		end)
		S.seq({
			{ 0.55, function()
				if me.alive then
					me.facing = toward
					S.pose(model, "ArmR", CFrame.Angles(math.rad(-120), 0, 0), 0.05)
				end
			end },
			{ 0.65, function()
				if not (me.alive and S.alive(rec)) then
					return
				end
				S.pose(model, "ArmR", CFrame.Angles(math.rad(30), 0, 0), 0.06)
				S.show("label", foot + UP * 2, { tx = "TOC!", c = WHITE })
				S.fx("thud", { pos = foot, r = 1.5 })
				local _, list = S.hit(me, foot, 2.5, 7 * k, { knock = 0, stun = 0.5, fx = rec.item.fx, bag = rec })
				for i = 1, #list do
					local o = list[i].u
					G.knock(o, UP * 30)
					S.say(G.pos(o) + UP * 3.5, "AHIA!", RED, 0.8)
				end
			end },
			{ 1.0, function()
				if me.alive and model.Parent then
					me.facing = away
					S.pose(model, "ArmR", CFrame.new(), 0.2)
					S.say(model, "...", WHITE, 0.6)
				end
			end },
		})
		return true
	end

	return {
		onSpawn = function(rec)
			for _, me in ipairs(rec.units) do
				if me.alive and me.model then
					S.hold(me, 1)
					S.say(me.model, "...", WHITE, 1)
				end
			end
		end,
		onUnit = function(u, rec)
			u.special = {
				every = 3.5 + math.random(),
				range = 9,
				pause = 1.4,
				fn = function(me, t)
					return bonk(me, t, rec)
				end,
			}
		end,
	}
end
