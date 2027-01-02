-- FANTASMINO (stella E, creature): i quattro fantasmini restano uno sciame, ma giocano a nascondino.
-- A turno uno dice "SSST..." e svanisce; accanto al nemico l'aria comincia a tremolare (onde chiare e
-- un cerchio azzurro: l'avviso). Dopo un attimo il fantasmino ricompare proprio li' con un "BU!":
-- chi c'e' dentro si spaventa, salta indietro col punto esclamativo e resta confuso per un momento.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local PALE = Color3.fromRGB(235, 245, 255)
	local SKY = Color3.fromRGB(150, 215, 255)
	local HIDE = { "SSST...", "CONTO IO!", "NON MI VEDI!", "TANA!" }

	-- svanisce o ricompare (ricorda la trasparenza di ogni pezzo)
	local function ghostAlpha(model, a, time)
		local parts = {}
		for _, d in ipairs(model:GetDescendants()) do
			if d:IsA("BasePart") then
				if d:GetAttribute("BaseT") == nil then
					d:SetAttribute("BaseT", d.Transparency)
				end
				parts[#parts + 1] = { d, d.Transparency, d:GetAttribute("BaseT") }
			end
		end
		S.anim(time, function(x)
			for i = 1, #parts do
				local p = parts[i]
				if p[1].Parent then
					local goal = p[3] + (1 - p[3]) * a
					p[1].Transparency = p[2] + (goal - p[2]) * x
				end
			end
		end)
	end

	local function boo(me, t, rec, idx)
		if me.busy or not (me.model and me.model.Parent and t and t.alive and S.alive(rec)) then
			return false
		end
		local item = rec.item
		local k = S.mul(item)
		local c = G.fxColor(item.fx, SKY)
		me.busy = true
		S.hold(me, 1.6)
		S.say(me.model, HIDE[(idx - 1) % #HIDE + 1], PALE, 0.7)
		ghostAlpha(me.model, 0.9, 0.35)
		-- il punto dove ricomparira': di fianco al nemico, bloccato adesso
		local tp = S.ground(G.pos(t))
		local side = G.flatDir(me.pos, tp)
		side = Vector3.new(-side.Z, 0, side.X) * ((idx % 2 == 0) and 1 or -1)
		local pop = S.ground(tp + side * 2.5)
		S.warn(tp, 3.2, 0.75, c)
		S.show("ring", tp + UP * 0.3, { c = PALE, r = 3.2, dur = 0.75 })
		S.show("glyphs", tp + UP * 2, { tx = "~", c = PALE, n = 5, mode = "orbit", dur = 0.75 })
		S.seq({
			{ 0.4, function()
				if me.alive then
					me.pos = pop
					me.facing = G.flatDir(pop, tp)
				end
			end },
			{ 0.75, function()
				if not (me.alive and S.alive(rec)) then
					me.busy = nil
					return
				end
				ghostAlpha(me.model, 0, 0.12)
				S.show("label", pop + UP * 4, { tx = "BU!", c = PALE, size = 1.2 })
				S.flash(pop + UP * 2, PALE, 4)
				local n, list = S.hit(me, tp, 3.2, 3 * k, { knock = 45, up = 12, fx = item.fx, bag = rec })
				for i = 1, math.min(#list, 2) do
					local o = list[i].u
					S.show("label", G.pos(o) + UP * 5, { tx = "!", c = c, size = 1.4 })
					S.status(o, "confuse", 1.2, 1, me)
				end
				if n == 0 then
					S.say(me.model, "UFFA...", PALE, 0.7)
				end
			end },
			{ 1.3, function()
				me.busy = nil
				S.release(me)
			end },
		})
		return true
	end

	return {
		onUnit = function(u, rec)
			local idx = #rec.units
			u.special = { every = 5, range = 40, pause = 0.6, next = G.now() + 0.3 + (idx - 1) * 0.7, fn = function(me, target)
				return boo(me, target, rec, idx)
			end }
		end,
	}
end
